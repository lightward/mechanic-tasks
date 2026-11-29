# frozen_string_literal: true

# Uses Mechanic's Liquid runtime with a fake read-only Shopify query result.
# No emails, Shopify mutations, or network requests are executed.
require 'json'
require File.join(File.expand_path(ARGV.fetch(0)), 'config/environment')
task = JSON.parse(File.read(File.expand_path('../tasks/email-your-team-a-pos-customer-follow-up-request.json', __dir__)))
contact = {'id' => 'gid://shopify/Customer/101', 'displayName' => 'Alex <Morgan>', 'email' => 'alex@example.com', 'phone' => '+12045550123'}
base = {'options' => {'pos_event_topic__required' => 'user/pos/customer_follow_up', 'email_recipients__email_array_required' => ['team@example.com']}, 'event' => {'topic' => 'user/pos/customer_follow_up', 'source' => 'pos', 'data' => {'pos' => {'form_id' => 'test-form'}, 'customer' => {'admin_graphql_api_id' => contact['id']}, 'answers' => {'note' => '<script>hello</script>'}}}, 'shop' => {'name' => 'Example', 'myshopify_domain' => 'example.myshopify.com', 'customer_email' => 'team@example.com'}}
checks = 0
check = lambda do |name, mutate = nil, result = {'data' => {'customer' => contact}}, &assertion|
  values = Marshal.load(Marshal.dump(base)); mutate&.call(values)
  context = Liquid::Context.new(values)
  context.add_filters(Module.new { define_method(:shopify) { |_query| result } })
  rendered = Liquid::Template.parse(task.fetch('script'), error_mode: :strict).render!(context).strip
  output = rendered.empty? ? {} : JSON.parse(rendered)
  raise "FAILED: #{name}: #{output.inspect}" unless assertion.call(output)
  puts "PASS: #{name}"; checks += 1
end
check.call('emails configured team with selected customer and escaped answers') { |r| r.dig('action','options','to') == ['team@example.com'] && r.dig('action','options','body').include?('Alex &lt;Morgan&gt;') && r.dig('action','options','body').include?('&lt;script&gt;') && r.dig('action','options','body').include?('/customers/101') }
check.call('zero questions still sends contact details', ->(v) {v['event']['data']['answers'] = {}}) { |r| r.dig('action','options','body').include?('alex@example.com') }
check.call('missing recipients never queues an email', ->(v) {v['options']['email_recipients__email_array_required'] = []}) { |r| r.key?('error') && !r.key?('action') }
check.call('ordinary admin customer events do not trigger this POS task', ->(v) {v['event']['topic'] = 'mechanic/user/customer'; v['event']['source'] = 'user'}) { |r| !r.key?('action') }
check.call('missing customer read produces an error, no email', nil, {'data' => {'customer' => nil}}) { |r| r.key?('error') && !r.key?('action') }
check.call('Shopify errors produce no email', nil, {'errors' => [{'message' => 'Denied'}]}) { |r| r.key?('error') && !r.key?('action') }
check.call('preview shows useful sample email', ->(v) {v['event']['preview'] = true; v['options'] = {}}) { |r| r.dig('action','type') == 'email' && r.dig('action','options','body').include?('Please call tomorrow') }
check.call('a changed custom topic works when subscriptions and form agree', ->(v) {v['options']['pos_event_topic__required'] = 'user/service/callback'; v['event']['topic'] = 'user/service/callback'}) { |r| r.dig('action','type') == 'email' }
check.call('a mismatched topic never sends email', ->(v) {v['event']['topic'] = 'user/pos/another'}) { |r| !r.key?('action') }
check.call('missing customer identity never sends email', ->(v) {v['event']['data']['customer'] = {}}) { |r| r.key?('error') && !r.key?('action') }
values = base['options']
subscription = Liquid::Template.parse(task.fetch('subscriptions_template')).render!('options' => values)
raise 'Subscription option does not match the event topic' unless subscription == base['event']['topic']
puts "#{checks} checks passed; no email sent."
