# frozen_string_literal: true
require 'json'
# Run from a configured mechanic-api checkout: bundle exec ruby /path/to/this/file.rb
# Shopify reads are stubbed; emitted actions are inspected, never performed.
require File.expand_path('config/environment', Dir.pwd)
task_path = File.expand_path('../tasks/publish-an-order-update-for-a-customer.json', __dir__)
task = JSON.parse(File.read(task_path))
module OfflineOrderRead
  def shopify(query)
    @context.registers[:queries] << query
    @context.registers[:order_response]
  end
end
Liquid::Environment.default.register_filter(OfflineOrderRead)
TOKEN = '12345678-1234-4234-8234-123456789abc'
KEY = "order-update-reply/aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/#{TOKEN}"
order = {'id'=>'gid://shopify/Order/42','name'=>'#1001','customer'=>{'id'=>'gid://shopify/Customer/21'},'metafield'=>{'type'=>'multi_line_text_field','value'=>'Original update','compareDigest'=>'digest-1'}}
base = {'event'=>{'id'=>'question-event-1','topic'=>'user/order_update/question','source'=>'order_status','data'=>{'form'=>{'id'=>'form-1','surface'=>'order_status'},'order'=>{'admin_graphql_api_id'=>order['id']},'customer'=>{'admin_graphql_api_id'=>order['customer']['id']},'answers'=>{'message'=>'Please change the engraving <script>bad</script>'}}},'task'=>Mechanic::Liquid::Drops::TaskDrop.new_with_context(ShopLiquidContext.new, Task.new(id: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa')),'options'=>task['options'].merge('team_email__email_required'=>'team@example.com'),'shop'=>{'myshopify_domain'=>'example.myshopify.com','name'=>'Example'},'cache'=>{}}
render = ->(values, resource = order) do
  context = Liquid::Context.new(values, {}, {queries: [], order_response: {'data'=>{'order'=>resource}}})
  text = Liquid::Template.parse(task['script'], error_mode: :strict).render!(context)
  rows = text.lines.reject { |l| l.strip.empty? }.map { |l| JSON.parse(l) }
  {actions: rows.filter_map { |r| r['action'] }, rows: rows, queries: context.registers[:queries]}
end
checks = 0
check = ->(name, &block) { raise "FAILED: #{name}" unless block.call; checks += 1; puts "PASS #{name}" }
copy = ->(v) { v.deep_dup }
question = render.call(base)
check.call('question first prepares a reply without publishing or emailing') { question[:actions].map { |a| a['type'] } == ['cache'] }
preparation = question[:actions].first
preparation_key = preparation['options'][1]
callback = copy.call(base)
callback['event'] = {'topic'=>'mechanic/actions/perform'}
callback['cache'][preparation_key] = preparation['options'][3]
check.call('preparation emits the callback metadata') { preparation['meta'] == {'stage'=>'prepare_order_reply','key'=>preparation_key} }
callback['action'] = {'type'=>preparation['type'],'meta'=>preparation['meta'],'run'=>{'id'=>TOKEN,'ok'=>true}}
prepared = render.call(callback)
check.call('preparation callback stores private reference, clears temporary data, then emails') {prepared[:actions].map { |a| a['type'] } == %w[cache cache email]}
cache_action, cleanup, email_action = prepared[:actions]
check.call('reply context expires in seven days and is private to task/action run') { cache_action['options'][0..2] == ['setex',KEY,604800] }
check.call('question uses actual TaskDrop without a fabricated task.run') {base['task'].run.nil?}
v=copy.call(callback); v['action']['run']['ok']=false
check.call('failed preparation never sends an email') {render.call(v)[:actions].empty?}
v=copy.call(callback); v['action']['meta']['stage']='another_stage'
check.call('unrelated callback does nothing') {render.call(v)[:actions].empty?}
v=copy.call(callback); v['cache']={}
check.call('expired preparation cannot send') {render.call(v)[:actions].empty?}
check.call('email goes only to configured team, replies to existing Mechanic inbox') { email_action.dig('options','to') == 'team@example.com' && email_action.dig('options','reply_to') == 'example@mail.usemechanic.com' }
check.call('customer HTML is escaped in notification') { email_action.dig('options','body').include?('&lt;script&gt;') && !email_action.dig('options','body').include?('<script>') }
reply = copy.call(base)
reply['event'] = {'topic'=>'mechanic/emails/received','source'=>'postmark'}
reply['cache'][KEY] = cache_action['options'][3]
reply['email'] = {'subject'=>'Re: '+email_action.dig('options','subject'),'from_full'=>{'email'=>'Team@Example.com'},'stripped_text_reply'=>"Your revised proof is ready.\nThanks!",'text_body'=>"Your revised proof is ready.\nPRIVATE QUOTED CHAIN",'headers'=>[{'name'=>'In-Reply-To','value'=>'<message@example.com>'}]}
result = render.call(reply)

check.call('valid reply queues mutation, consumes token, then confirms') { result[:actions].map { |a| a['type'] } == %w[shopify cache email] }
mutation = result[:actions][0]['options']
mutation = mutation.fetch('query') if mutation.is_a?(Hash)
check.call('mutation uses only extracted reply and binds order and digest') { mutation.include?(order['id']) && mutation.include?('digest-1') && mutation.include?('Your revised proof is ready.') && !mutation.include?('PRIVATE QUOTED CHAIN') }
check.call('confirmation is only to merchant') { result[:actions].last.dig('options','to') == 'team@example.com' }
check.call('actions are sequential and halt on failures') { task['perform_action_runs_in_sequence'] && task['halt_action_run_sequence_on_error'] }
[
 ['wrong sender', ->(v) {v['email']['from_full']['email']='attacker@example.com'}],
 ['expired token', ->(v) {v['cache']={}}],
 ['wrong subject token', ->(v) {v['email']['subject']='Re: another question'}],
 ['wrong source', ->(v) {v['event']['source']='user'}],
 ['automatic reply', ->(v) {v['email']['headers'] << {'name'=>'Auto-Submitted','value'=>'auto-replied'}}],
 ['changed destination', ->(v) {v['options']['metafield_key__required']='another_key'}],
 ['another installed task', ->(v) {v['task']=Mechanic::Liquid::Drops::TaskDrop.new_with_context(ShopLiquidContext.new, Task.new(id: 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'))}]
].each do |name, change|
 v=copy.call(reply); change.call(v)
 check.call("#{name} causes no action") {render.call(v)[:actions].empty?}
end
v=copy.call(reply); v['email']['stripped_text_reply']=''
check.call('missing extracted reply sends explanation without publishing raw body') {render.call(v)[:actions].map { |a| a['type'] } == ['email']}
v=copy.call(order); v['customer']['id']='gid://shopify/Customer/22'
check.call('changed customer blocks reply') {render.call(reply,v)[:actions].empty?}
check.call('changed customer blocks question notification') {render.call(base,v)[:actions].empty?}
v=copy.call(order); v['metafield']['compareDigest']='new-digest'
check.call('stale reply cannot overwrite a newer update') {render.call(reply,v)[:actions].map { |a| a['type'] } == ['email']}
v=copy.call(reply); v['cache']={}
check.call('consumed reply cannot be replayed') {render.call(v)[:actions].empty?}
v=copy.call(base); v['event']={'topic'=>'mechanic/user/form'}; v['input']={'order_id'=>'42','message'=>'Manual update'}
check.call('manual publishing remains supported') {render.call(v)[:actions].map { |a| a['type'] } == ['shopify']}
v['input']['order_id']='not-an-id'
check.call('invalid manual ID causes no action') {render.call(v)[:actions].empty?}
task['subscriptions'].each do |topic|
 v=copy.call(base); v['event']={'topic'=>topic,'preview'=>true}; v['email']={}; v['action']=callback['action']
 check.call("preview renders #{topic}") {!render.call(v)[:actions].empty?}
end
v=copy.call(reply); v['email']['stripped_text_reply']='x' * 5001
check.call('oversized reply cannot publish') {render.call(v)[:actions].map { |a| a['type'] } == ['email']}
v=copy.call(reply); v['email']['stripped_text_reply']='answer\n[Mechanic update '+TOKEN+']'
check.call('quoted starter reference cannot be published') {render.call(v)[:actions].map { |a| a['type'] } == ['email']}
v=copy.call(order); v['metafield']['type']='json'
check.call('nontext metafield cannot be replaced') {render.call(reply,v)[:actions].empty?}
v=copy.call(reply); v['email']['stripped_text_reply']='Original update'
check.call('identical answer consumes reference and confirms without write') {render.call(v)[:actions].map { |a| a['type'] } == %w[cache email]}
v=copy.call(base); v['event']['source']='webhook'
check.call('untrusted form source cannot notify merchant') {render.call(v)[:actions].empty?}
v=copy.call(base); v['options']['team_email__email_required']=''
check.call('unconfigured inbox does not send') {render.call(v)[:actions].empty?}
v=copy.call(base); v['options']['metafield_namespace__required']='bad namespace'
check.call('invalid metafield namespace does not act') {render.call(v)[:actions].empty?}
installation = Task.new(script: task.fetch('script'), options: base.fetch('options'), enabled: true)
installation.send(:validate_required_options_are_present)
check.call('configured task can be enabled without manual inputs') {installation.errors.empty?}
check.call('manual inputs remain in Run task form') {installation.option_specs.select { |spec| spec[:userform] }.map { |spec| spec[:name] }.sort == %w[message order_id]}
parsed = GraphQL.parse(mutation)
inputs = parsed.definitions.first.selections.first.arguments.first.value.first.arguments.to_h { |a| [a.name, a.value] }
check.call('rendered mutation preserves exact body and conditional write') { inputs == {'ownerId'=>order['id'],'namespace'=>'custom','key'=>'mechanic_customer_update','type'=>'multi_line_text_field','value'=>reply['email']['stripped_text_reply'],'compareDigest'=>'digest-1'} }
File.write('/private/tmp/order-information-rendered.graphql', mutation)
File.write('/private/tmp/order-information-query.graphql', result[:queries].first)
puts "#{checks} checks passed; no live reads or actions performed."
