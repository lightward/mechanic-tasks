# Run with bundle exec ruby /path/to/this/file.rb from a mechanic-api checkout.
# Render exact library Liquid with local responses. No actions or live API calls.
require "json"
require File.expand_path("config/environment", Dir.pwd)

module AnnotationFixtures
  def shopify(query)
    GraphQL.parse(query)
    @context.registers[:queries] << query
    @context.registers[:responses].shift || raise("Unexpected Shopify read")
  end
end
Liquid::Environment.default.register_filter(AnnotationFixtures)

def load_task(name)
  JSON.parse(File.read(File.expand_path("../tasks/#{name}.json", __dir__)))
end

def assert(condition, label)
  raise label unless condition
end

TIME = "2026-11-25T16:00:00Z"
CALLBACK = "mechanic/actions/perform"
FLAG = "add_annotations_to_shopify_analytics__boolean"
ID = "gid://shopify/AnalyticsAnnotation/111"
HOURLY = "mechanic/scheduler/hourly"

def render(task, topic: HOURLY, data: {}, source: "scheduler", preview: false, options: {}, cache: {}, responses: [])
  assigns = {
    "event" => {"topic" => topic, "data" => data, "created_at" => TIME, "preview" => preview, "source" => source},
    "task" => {"id" => "t1"}, "shop" => {"name" => "Test", "currency" => "CAD", "customer_email" => "shop@example.com"},
    "options" => task["options"].merge(options), "cache" => cache, "input" => data,
    "action" => data,
  }
  queries = []
  context = Liquid::Context.new(assigns, {}, {responses: responses.dup, queries: queries})
  output = Time.use_zone("America/Winnipeg") do
    Liquid::Template.parse(task.fetch("script"), error_mode: :strict).render!(context)
  end
  rows = output.lines.reject { |line| line.strip.empty? }.map { |line| JSON.parse(line) }
  actions = rows.filter_map { |line| line["action"] }
  actions.each do |action|
    next unless marker?(action)
    opts = action.fetch("options")
    GraphQL.parse(opts.fetch("query"))
    input = opts.fetch("variables").fetch("input")
    assert(opts["query"].include?("userErrors"), "Missing mutation errors")
    assert(input.fetch("title", "").size <= 75 && input.fetch("description", "").size <= 150, "Invalid marker length")
  end
  actions
end

def marker?(action)
  action["type"] == "shopify" && action["options"].is_a?(Hash) && action["options"]["query"].to_s.include?("analyticsAnnotation")
end

def marker(actions)
  actions.select { |a| marker?(a) }.sole
end

def input(action)
  action.dig("options", "variables", "input")
end

def result(action, key: "analyticsAnnotationCreate", id: ID, errors: [], ok: true)
  {"type" => "shopify", "meta" => action["meta"], "run" => {
    "ok" => ok, "result" => {"data" => {key => {"analyticsAnnotation" => {"id" => id}, "userErrors" => errors}}},
  }}
end

def apply_cache(actions, cache)
  actions.select { |a| a["type"] == "cache" }.each do |a|
    op, key, value = a.fetch("options")
    assert(a["options"].last["__perform_event"] == false, "Cache action could loop")
    case op
    when "set" then cache[key] = value
    when "del" then cache.delete(key)
    else raise "Unknown operation"
    end
  end
end

def annotation(name)
  load_task("mark-#{name}-on-shopify-analytics-charts")
end

stock = annotation("bestseller-stockouts")
automatic = annotation("automatic-discount-changes")
manual = annotation("a-store-change")

[stock, automatic, manual].each do |task|
  fixtures = task.fetch("preview_event_definitions")
  assert(fixtures.pluck("event_attributes").pluck("topic").uniq.sort == task["subscriptions"].sort, "Missing preview topic")
  fixtures.each do |test|
    attrs = test.fetch("event_attributes")
    actions = render(task, topic: attrs["topic"], data: attrs["data"], preview: true, responses: [{}, {}])
    expected = test.fetch("expected_actions").transform_values { |rule| rule.fetch("count") }
    assert(actions.pluck("type").tally == expected, "#{task['name']} – #{test['description']}")
  end
end

def ranking(rows = [{"product_id" => "123", "total_sales" => "180"}])
  {"data" => {"ranking" => {"parseErrors" => [], "tableData" => {"rows" => rows}},
    "store" => {"parseErrors" => [], "tableData" => {"rows" => [{"total_sales" => "1000.00"}]}}}}
end

def product(flags, more: false)
  {"data" => {"product" => {"title" => "Blue \"hoodie\"", "status" => "ACTIVE", "onlineStoreUrl" => "https://example.com/products/test",
    "variants" => {"nodes" => flags.map { |flag| {"availableForSale" => flag} },
      "pageInfo" => {"hasNextPage" => more, "endCursor" => more ? "cursor" : nil}}}}}
end

sold = product([false, false])
restocked = product([false, true])
[[], [nil], [true], [false, true]].each do |flags|
  assert(render(stock, responses: [ranking, product(flags)]).empty?, "Invalid stockout")
end
assert(render(stock, responses: [ranking, product([false], more: true), restocked]).empty?, "Skipped page")
assert(render(stock, responses: [ranking] + [product([false], more: true)] * 10).empty?, "Incomplete scan")
assert(render(stock, responses: [{"errors" => ["failed"]}]).empty?, "Report failure")
cache = {}
actions = render(stock, responses: [ranking, sold])
opening = marker(actions)
assert(input(opening)["description"].include?("18.0%"), "Incorrect sales share")
assert(input(opening).fetch("endedAt").nil? && input(opening)["startedAt"] == TIME, "No open interval")
apply_cache(actions, cache)
[result(opening, ok: false), result(opening, errors: ["denied"]), result(opening, id: nil)].each do |bad|
  assert(render(stock, topic: CALLBACK, data: bad).empty?, "Recorded failed marker")
end
apply_cache(render(stock, topic: CALLBACK, data: result(opening)), cache)
repeat = render(stock, cache: cache, responses: [ranking, sold])
assert(repeat.none? { |a| marker?(a) }, "Duplicate stockout")
assert(render(stock, cache: cache, responses: [ranking, {"errors" => ["failed"]}]).none? { |a| marker?(a) }, "Failed read ended a stockout")
closing = marker(render(stock, cache: cache, responses: [ranking([]), restocked]))
assert(closing.dig("options", "variables", "id") == ID && input(closing) == {"endedAt" => TIME}, "Lost product after rank change")
key = "analyticsAnnotationUpdate"
assert(render(stock, topic: CALLBACK, cache: cache, data: result(closing, key: key, id: "stale")).empty?, "Stale confirmation")
apply_cache(render(stock, topic: CALLBACK, cache: cache, data: result(closing, key: key)), cache)
assert(marker(render(stock, cache: cache, responses: [ranking, sold])).dig("meta", "stage") == "open", "Could not reopen")

def offer(summary, status: "ACTIVE")
  {"data" => {"discountNode" => {"discount" => {"__typename" => "DiscountAutomaticFreeShipping", "title" => "Free shipping",
    "status" => status, "createdAt" => TIME, "summary" => summary}}}}
end
cache = {}
opts = {"automatic_discount_id__required" => "123"}
baseline = render(automatic, responses: [offer("Over $75")], options: opts)
assert(baseline.pluck("type") == ["cache"], "Unexpected baseline marker")
apply_cache(baseline, cache)
changed = marker(render(automatic, cache: cache, responses: [offer("Over $100")], options: opts))
assert(input(changed)["description"] == "Over $75 → Over $100", "Offer comparison")
apply_cache(render(automatic, topic: CALLBACK, data: result(changed), options: opts), cache)
assert(render(automatic, cache: cache, responses: [offer("Over $100")], options: opts).pluck("type") == ["cache"], "Duplicate discount change")

payload = {"title" => "Warehouse \n cutoff", "type" => "warehouse_change"}
["task:123", "webhook_token:123"].each do |source|
  note = marker(render(manual, topic: "user/analytics/annotate", source: source, data: payload))
  assert(input(note)["type"] == "warehouse_change" && input(note)["title"] == payload["title"], "Lost custom event")
end
assert(render(manual, topic: "user/analytics/annotate", source: "manual", data: payload).empty?, "Unexpected event source")

price = load_task("advanced-scheduled-price-changes")
sections = load_task("advanced-scheduled-section-publishing")
[price, sections].each do |task|
  assert(task["options"].fetch(FLAG) == false, "Annotations must be opt-in")
end

[true, false].each do |enabled|
  opts = {FLAG => enabled, "theme_id__number_required" => 123, "template_names_and_section_ids_to_publish__keyval_multiline" => {"index" => "hero"}}
  events = sections["preview_event_definitions"].map { |e| e.dig("event_attributes", "data") }
  write = render(sections, topic: CALLBACK, options: opts, data: events[0]).sole
  assert(write["options"].first == "put", "Expected a theme write")
  saved = events[1].merge("meta" => write["meta"])
  assert(render(sections, topic: CALLBACK, options: opts, data: saved).count { |a| marker?(a) } == (enabled ? 1 : 0), "Section callback")
  events.drop(2).each do |event|
    assert(render(sections, topic: CALLBACK, options: opts, data: event).empty?, "Invalid section callback")
  end
  already_live = events[0].deep_dup
  already_live["run"]["result"]["asset"]["value"] = '{"sections":{"hero":{"disabled":false}}}'
  noop = render(sections, topic: CALLBACK, options: opts, data: already_live).sole
  assert(noop["meta"].nil?, "Section state unchanged")

  opts = {FLAG => enabled, "notification_email_recipients__array_required" => ["team@example.com"]}
  events = price["preview_event_definitions"].map { |e| e.dig("event_attributes", "data") }
  start = render(price, topic: CALLBACK, data: events[0], options: opts)
  assert(start.count { |a| marker?(a) } == (enabled ? 1 : 0), "Promotion opt-in")
  events.drop(3).each do |event|
    assert(render(price, topic: CALLBACK, data: event, options: opts).empty?, "Invalid price callback")
  end
  %w[start end].each do |phase|
    actions = render(price, topic: "user/price_changes/#{phase}", options: opts, preview: true, responses: [{}] * 5)
    confirm = actions.select { |a| a.dig("meta", "stage") == phase }
    assert(confirm.size == (enabled ? 1 : 0), "Missing sample batch")
    assert(actions.none? { |a| marker?(a) }, "Marked before callback")
    assert(actions.count { |a| a["type"] == "email" } == 1, "Lost notification")
  end
  next unless enabled
  cache = {}
  assert(input(marker(start))["endedAt"].present?, "Missing planned end")
  apply_cache(render(price, topic: CALLBACK, options: opts, data: result(marker(start))), cache)
  assert(render(price, topic: CALLBACK, data: events[0], options: opts, cache: cache).empty?, "Duplicate price marker")
  update = marker(render(price, topic: CALLBACK, data: events[1], options: opts, cache: cache))
  assert(update.dig("options", "variables", "id") == ID && input(update)["endedAt"] == TIME, "Rollback did not update the same marker")
end
puts "Passed Shopify Analytics annotation checks for three new tasks and two opt-in updates"
