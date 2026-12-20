# From a mechanic-api checkout, run bundle exec ruby /path/to/this/file.rb.
# Use Mechanic's Liquid renderer, supplying only local Shopify responses.
require "json"
require File.expand_path("config/environment", Dir.pwd)

module AnalyticsFixtures
  def shopify(query)
    GraphQL.parse(query)
    @context.registers.fetch(:queries) << query
    @context.registers.fetch(:responses).shift || raise("Unexpected Shopify query")
  end
end
Liquid::Environment.default.register_filter(AnalyticsFixtures)

def load_task(slug, metric, threshold)
  task = JSON.parse(File.read(File.expand_path("../tasks/#{slug}.json", __dir__)))
  watch = task.fetch("shopifyql_events").sole
  raise "Wrong subscription" unless task.fetch("subscriptions") == [watch["topic"]]
  raise "Wrong event" unless watch.values_at("metric", "operator", "threshold", "trigger_mode") == [metric, "gte", threshold, "daily"]
  task
end

search = load_task("email-your-team-when-product-searches-return-no-results", "searches", "25")
paid = load_task("email-your-team-about-paid-traffic-to-sold-out-products", "sessions", "500")
search_filter = "search_results_were_returned = false AND is_product_search_query = true"
paid_filter = "traffic_type = 'paid'"
raise "Wrong search query" unless search["shopifyql_events"].sole["query"] == "FROM searches SHOW searches WHERE #{search_filter} DURING today"
raise "Wrong paid query" unless paid["shopifyql_events"].sole["query"] == "FROM sessions SHOW sessions WHERE #{paid_filter} DURING today"

def render(task, rows: [], products: [], changes: {}, preview: false, recipients: ["hello@example.com"], errors: [])
  watch = task.fetch("shopifyql_events").sole
  reading = watch.slice("metric", "threshold", "operator").merge(
    "checked_at" => "2026-12-20T04:55:00Z", "value" => watch["threshold"] + ".0", "previous_value" => nil,
  ).merge(changes)
  data = {
    "event" => {"topic" => watch["topic"], "data" => reading, "preview" => preview},
    "options" => {"email_recipients__email_array_required" => recipients},
    "shop" => {"name" => "Demo <Shop>", "myshopify_domain" => "demo.myshopify.com", "admin_url" => "https://admin.shopify.com/store/demo/"},
  }
  report = {"data" => {"shopifyqlQuery" => {"tableData" => {"rows" => rows}, "parseErrors" => errors}}}
  responses = [report] + products.map { |product| {"data" => {"productByIdentifier" => product}} }
  queries = []
  context = Liquid::Context.new(data, {}, {responses: responses, queries: queries})
  output = Time.use_zone("America/Winnipeg") { Liquid::Template.parse(task["script"], error_mode: :strict).render!(context) }
  lines = output.lines.reject { |line| line.strip.empty? }.map { |line| JSON.parse(line) }
  if errors.any?
    raise "Expected a report error" unless lines.any? { |line| line["error"] }
  end
  emails = lines.filter_map { |line| line["action"] }.map do |action|
    raise "Unexpected action" unless action.fetch("type") == "email"
    action.fetch("options")
  end
  [emails, queries]
end

[search, paid].each do |task|
  [{"value" => nil}, {"value" => "bad"}, {"value" => "1"}, {"metric" => "orders"}, {"operator" => "gt"}, {"checked_at" => nil}].each do |changes|
    raise "Expected a no-op" unless render(task, changes: changes) == [[], []]
  end
  raise "Report error sent email" unless render(task, errors: ["invalid"]).first.empty?
  samples, queries = render(task, preview: true, products: [{}], recipients: [])
  raise "Missing preview" unless samples.sole["to"] == "team@example.com"
  small = render(task, preview: true, products: [{}], changes: {"value" => "2", "threshold" => "1"}).first.sole
  raise "Sample exceeds total" unless small["body"].include?(task == paid ? "(2 paid visits)" : "No terms")
  raise "Wrong shop date" unless queries.first.include?("SINCE 2026-12-19 UNTIL 2026-12-19")
end

terms = [
  ["bags & hats", 7], ["<b>red", 6], ["one-off", 1], ["555-555-0100", 5], ["customer@example.com", 3],
].map { |term, count| {"search_query" => term, "searches" => count.to_s} }
emails, queries = render(search, rows: terms, recipients: ["first@example.com", "second@example.com", "first@example.com"])
raise "Wrong recipients" unless emails.pluck("to") == ["first@example.com", "second@example.com"]
raise "Wrong breakdown" unless [search_filter, "GROUP BY search_query", "HAVING searches >= 3", "ORDER BY searches DESC", "LIMIT 5"].all? { |clause| queries.sole.include?(clause) }
body = emails.first["body"]
raise "Missing or unsafe search terms" unless body.include?("bags &amp; hats") && body.include?("&lt;b&gt;red") && !body.match?(/555|customer@|one-off|<b>/)
raise "Wrong total" unless emails.first["subject"] == "25 product searches returned no results"
summary = render(search, changes: {"value" => "9", "threshold" => "8"}).first.sole
raise "Missing summary" unless summary["body"].include?("No terms") && summary["subject"].start_with?("9 ")

def product(availability, more: false)
  {
    "title" => "Bag & <strap>", "status" => "ACTIVE", "onlineStoreUrl" => "https://example.com/products/bag",
    "variants" => {"nodes" => availability.map { |value| {"availableForSale" => value} },
      "pageInfo" => {"hasNextPage" => more, "endCursor" => more ? "next" : nil}},
  }
end
def visits(path, count)
  {"landing_page_path" => path, "sessions" => count.to_s}
end

pages = [visits("/products/bag", 8), visits("/fr/products/bag?color=red", 4), visits("/collections/all/products/bag", 2), visits("/collections/other", 7)]
unavailable = product([false, false])
first_page = product([false], more: true)
emails, queries = render(paid, rows: pages, products: [first_page, unavailable])
raise "Wrong paid breakdown" unless [paid_filter, "GROUP BY landing_page_path", "ORDER BY sessions DESC", "LIMIT 20"].all? { |clause| queries.first.include?(clause) }
raise "Duplicate or incomplete lookups" unless queries.length == 3 && queries[1].include?('handle: "bag"') && queries.last.include?('after: "next"')
raise "Wrong count or unsafe title" unless emails.sole["body"].include?("14 paid visits") && emails.sole["body"].include?("Bag &amp; &lt;strap&gt;")
raise "Wrong link" unless emails.sole["body"].include?('href="https://example.com/products/bag"')
raise "Empty report triggered" unless render(paid).first.empty?
[[product([true, false])], [first_page, product([true])], [product([nil])], [product([])], [nil],
 [unavailable.merge("status" => "DRAFT")], [unavailable.merge("onlineStoreUrl" => nil)]].each do |products|
  raise "False sold-out alert" unless render(paid, rows: pages, products: products).first.empty?
end
puts "Passed ShopifyQL search and paid traffic email checks"
