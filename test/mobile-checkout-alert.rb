# Run from a mechanic-api checkout with bundle exec ruby /path/to/this/file.rb.
# Render the library task locally without sending a Slack message.
require "json"
require File.expand_path("config/environment", Dir.pwd)

task = JSON.parse(File.read(File.expand_path("../tasks/send-a-slack-alert-when-mobile-checkout-conversion-drops.json", __dir__)))
watch = task.fetch("shopifyql_events").sole
raise "Wrong subscription" unless task.fetch("subscriptions") == [watch.fetch("topic")]
raise "Wrong trigger" unless watch.values_at("metric", "operator", "threshold", "trigger_mode") == ["mobile_checkout_percent", "lt", "40", "crossing"]
raise "Wrong query" unless watch.fetch("query") == "FROM sessions SHOW checkout_conversion_rate * 100 AS mobile_checkout_percent WHERE session_device_type = 'mobile' SINCE -24h UNTIL now"

render = lambda do |previous, value, threshold: "40.0", preview: false|
  reading = watch.slice("metric", "operator").merge("previous_value" => previous, "value" => value, "threshold" => threshold)
  values = {
    "event" => {"topic" => watch.fetch("topic"), "data" => reading, "preview" => preview},
    "options" => {"slack_account__required" => "demo", "slack_channel_id__required" => "C0123456789"},
    "shop" => {"myshopify_domain" => "demo.myshopify.com", "admin_url" => "https://admin.shopify.com/store/demo/"},
  }
  output = Liquid::Template.parse(task.fetch("script"), error_mode: :strict).render!(Liquid::Context.new(values))
  output.lines.reject { |line| line.strip.empty? }.filter_map { |line| JSON.parse(line)["action"] }
end

[[nil, "30"], ["45", "40"], ["38", "30"], ["30", "50"], ["41", nil], ["41", "n/a"]].each do |previous, value|
  raise "Unexpected alert for #{[previous, value].inspect}" unless render.call(previous, value).empty?
end
raise "Ignored custom threshold" unless render.call("41", "35", threshold: "25").empty?
raise "Missed a real zero" unless render.call("40", "0").size == 1

[true, false].each do |preview|
  action = render.call("26", "24.5", threshold: "25.0", preview: preview).sole
  post = action.fetch("options")
  raise "Wrong action" unless action["type"] == "slack" && post["url_path"] == "/chat.postMessage"
  raise "Wrong destination" unless post["account"] == "demo" && post.dig("body", "channel") == "C0123456789"
  text = post.dig("body", "text")
  raise "Missing values" unless text.include?("25%") && text.include?("24.5%") && text.include?("demo/analytics")
end
puts "PASS mobile checkout alert, quiet readings, zero, custom threshold, preview and Slack payload"
