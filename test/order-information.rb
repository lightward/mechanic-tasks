# frozen_string_literal: true

# Run from a configured mechanic-api checkout with RAILS_ENV=test.
require 'json'
require File.expand_path('config/environment', Dir.pwd)
module OrderInformationOfflineRead
  def shopify(query)
    @context.registers[:reads] << query
    @context.registers[:response]
  end
end
Liquid::Environment.default.register_filter(OrderInformationOfflineRead)
task = JSON.parse(File.read(File.expand_path('../tasks/publish-an-order-update-for-a-customer.json', __dir__)))
installation = Task.new(script: task.fetch('script'), options: task.fetch('options'), enabled: true)
installation.send(:validate_required_options_are_present)
raise 'Manual inputs prevent enabling the starter' if installation.errors.any?
raise 'Manual inputs missing from run form' unless installation.option_specs.select { |spec| spec[:userform] }.map { |spec| spec[:name] }.sort == %w[message order_id]
response = {'data'=>{'order'=>{'id'=>'gid://shopify/Order/202','customer'=>{'id'=>'gid://shopify/Customer/101'},'metafield'=>nil}}}
render = lambda do |topic, input = {}, data: {}, source: nil, preview: false, result: response, options: task['options']|
  values = {'event'=>{'topic'=>topic,'source'=>source,'data'=>data,'preview'=>preview},'input'=>input,'options'=>options}
  registers = {reads: [], response: result}
  output = Liquid::Template.parse(task['script'], error_mode: :strict).render!(Liquid::Context.new(values, {}, registers))
  objects = output.lines.map(&:strip).reject(&:empty?).map { |line| JSON.parse(line) }
  [objects, registers[:reads]]
end
message = "Your proof is ready.\n\"Quoted\" <b>plain text</b>"
objects, reads = render.call('mechanic/user/form', {'order_id'=>'202','message'=>message})
action = objects.find { |o| o['action'] }&.dig('action')
raise 'Expected Shopify mutation' unless action && action['type'] == 'shopify'
mutation = GraphQL.parse(action['options'])
inputs = mutation.definitions.first.selections.first.arguments.first.value.first.arguments.to_h { |a| [a.name, a.value] }
raise 'Wrong mutation values' unless inputs == {'ownerId'=>'gid://shopify/Order/202','namespace'=>'custom','key'=>'mechanic_customer_update','type'=>'multi_line_text_field','value'=>message}
raise 'Missing read' unless reads.one?
Pathname.new('/private/tmp/order-information-rendered.graphql').write(action['options'])
data = {'customer'=>{'admin_graphql_api_id'=>'gid://shopify/Customer/101'},'order'=>{'admin_graphql_api_id'=>'gid://shopify/Order/202'},'form'=>{'surface'=>'order_status'},'answers'=>{'message'=>'Can I change it?'}}
objects, = render.call('user/order_update/question', data: data, source: 'order_status')
raise 'Question must only log' unless objects.one? && objects.first.dig('log','question') == 'Can I change it?'
objects, = render.call('user/order_update/question', data: data, source: 'webhook')
raise 'Wrong source accepted' if objects.any? { |o| o['action'] }
changed = Marshal.load(Marshal.dump(response)); changed['data']['order']['customer']['id']='gid://shopify/Customer/999'
objects, = render.call('user/order_update/question', data: data, source: 'order_status', result: changed)
raise 'Changed ownership not rejected' unless objects.any? { |o| o['error'] }
%w[mechanic/user/form user/order_update/question].each do |topic|
  objects, reads = render.call(topic, preview: true, result: nil)
  raise 'Preview did not read' unless reads.one?
  raise 'Manual preview did not declare write' if topic == 'mechanic/user/form' && objects.none? { |o| o['action'] }
end
same = Marshal.load(Marshal.dump(response)); same['data']['order']['metafield']={'type'=>'multi_line_text_field','value'=>message}
objects, = render.call('mechanic/user/form', {'order_id'=>'202','message'=>message}, result: same)
raise 'Unchanged message wrote again' if objects.any? { |o| o['action'] }
wrong_type = Marshal.load(Marshal.dump(response)); wrong_type['data']['order']['metafield']={'type'=>'json','value'=>'{}'}
objects, = render.call('mechanic/user/form', {'order_id'=>'202','message'=>message}, result: wrong_type)
raise 'Wrong type not rejected' unless objects.any? { |o| o['error'] }
objects, = render.call('mechanic/user/form', {'order_id'=>'not-an-id','message'=>message})
raise 'Invalid ID not rejected' unless objects.any? { |o| o['error'] }
objects, = render.call('mechanic/user/form', {'order_id'=>'202','message'=>'x' * 5001})
raise 'Oversized text not rejected' unless objects.any? { |o| o['error'] }
["123gid://shopify/Order/456", "202\n999"].each do |invalid|
  objects, reads = render.call('mechanic/user/form', {'order_id'=>invalid,'message'=>message})
  raise 'Malformed ID accepted' unless objects.any? { |o| o['error'] } && reads.empty?
end
puts '13 order information task checks passed; no live reads or actions performed.'
