# Run from a mechanic-api checkout with bundle exec ruby /path/to/this/file.rb.
# Render the actual library tasks offline. Never send the emitted email.
require "json"
require File.expand_path("config/environment", Dir.pwd)

module OfflineAccountReads
  def shopify(_query)
    @context.registers.fetch(:response)
  end
end
Liquid::Environment.default.register_filter(OfflineAccountReads)

%w[account order].each do |kind|
  task = JSON.parse(File.read(File.expand_path("../tasks/email-your-team-a-customer-#{kind}-request.json", __dir__)))
  surface = kind == "account" ? "customer_account" : "order_status"
  options = task.fetch("options").merge("email_recipients__email_array_required" => ["team@example.com"])
  customer = {"id" => "gid://shopify/Customer/21", "email" => "shopper@example.com", "displayName" => "Shopper"}
  order = {"id" => "gid://shopify/Order/42", "name" => "#1001", "customer" => customer}
  data = {
    "customer" => {"admin_graphql_api_id" => customer["id"]},
    "order" => {"admin_graphql_api_id" => order["id"]},
    "form" => {"id" => "form-id", "surface" => surface},
    "answers" => {"email" => "untrusted@example.com", "message" => "Can I change my address?"},
  }
  event = {"source" => surface, "topic" => options.fetch("event_topic__required"), "data" => data}
  render = lambda do |input|
    values = {"event" => input, "options" => options, "shop" => {"customer_email" => "store@example.com", "name" => "Shop"}}
    response = {"data" => {"customer" => customer, "order" => order}}
    context = Liquid::Context.new(values, {}, {response: response})
    output = Liquid::Template.parse(task.fetch("script"), error_mode: :strict).render!(context)
    output.lines.reject { |line| line.strip.empty? }.filter_map { |line| JSON.parse(line)["action"] }
  end

  raise "wrong surface" unless render.call(event.merge("source" => "pos")).empty?
  raise "wrong topic" unless render.call(event.merge("topic" => "user/other/request")).empty?
  raise "preview" unless render.call(event.merge("preview" => true)).dig(0, "options", "reply_to") == "alex@example.com"
  actions = render.call(event)
  raise "unexpected actions" unless actions.map { |action| action["type"] } == ["email"]
  email = actions.first.fetch("options")
  raise "wrong recipient" unless email["to"] == ["team@example.com"]
  raise "wrong reply address" unless email["reply_to"] == customer["email"]
  customer["email"] = nil
  fallback = render.call(event).first.fetch("options")
  raise "missing fallback" unless fallback["reply_to"] == "store@example.com" && fallback["body"].include?("No email address")
  if kind == "order"
    customer["id"] = "gid://shopify/Customer/22"
    raise "changed order owner" unless render.call(event).empty?
  end
  puts "PASS #{surface} notification, reply routing, preview and rejected events"
end
