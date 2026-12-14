# frozen_string_literal: true

# From a configured mechanic-api checkout, use the test environment and run
# bundle exec ruby ../mechanic-tasks/test/discount-budget.rb .
# All GraphQL responses are fixtures. No actions run.
require "json"
require File.expand_path("config/environment", ARGV.fetch(0))

module OfflineShopifyRead
  def shopify(query)
    state = @context.registers[:offline_reads]
    state[:queries] << query
    state[:responses].shift || raise("unexpected query")
  end
end

Liquid::Environment.default.register_filter(OfflineShopifyRead)
SOURCE = JSON.parse(File.read(File.expand_path("../tasks/monitor-a-discount-code-budget.json", __dir__)))
FUNC = "11111111-1111-4111-8111-111111111111"
START = (Time.now.utc - 3600).iso8601

def order_page(*amounts, more: false, truncated: false, currency: "USD")
  allocation = ->(amount, code = "SALE") { { "allocatedAmountSet" => { "shopMoney" => { "amount" => amount.to_s, "currencyCode" => currency } }, "discountApplication" => { "code" => code } } }
  item = { "discountAllocations" => [allocation.call("500", "OTHER"), *amounts.map { |n| allocation.call(n) }] }
  row = { "test" => false, "lineItems" => { "pageInfo" => { "hasNextPage" => truncated }, "nodes" => [item] }, "shippingLines" => { "pageInfo" => { "hasNextPage" => false }, "nodes" => [] } }
  ignored = row.deep_dup
  ignored["lineItems"]["nodes"].first["discountAllocations"] << allocation.call("500")
  { "data" => { "orders" => { "pageInfo" => { "hasNextPage" => more, "endCursor" => "after1" }, "nodes" => [row, ignored.merge("test" => true), ignored.merge("cancelledAt" => START)] } } }
end

def render_task(pages = [], opts: {}, app: true, owner: FUNC, status: "ACTIVE", start: START, preview: false, callback: nil, trigger: "SALE", codes: ["SALE"], cache: {}, missing: false)
  opts = SOURCE["options"].merge(
    "budget__number_required" => "100",
    "discount_code__required" => "SALE",
    "mechanic_function_id" => app ? FUNC : "",
    "email_recipients__email_array_required" => ["ops@example.com"],
  ).merge(opts)
  node = {
    "id" => "gid://shopify/DiscountCodeNode/123",
    "configuration" => { "jsonValue" => { "manager" => "mechanic-functions-v1", "draftId" => owner } },
    "codeDiscount" => {
      "__typename" => app ? "DiscountCodeApp" : "DiscountCodeBasic",
      "startsAt" => start, "status" => status,
      "codes" => { "nodes" => codes.map { |code| { "code" => code } } },
    },
  }
  values = {
    "task" => { "id" => "1" }, "action" => callback,
    "event" => { "preview" => preview, "topic" => callback ? "mechanic/actions/perform" : "shopify/orders/create" },
    "order" => { "discount_codes" => [{ "code" => trigger }] },
    "options" => opts, "cache" => cache,
  }
  state = { queries: [], responses: [{ "data" => { "codeDiscountNodeByCode" => missing ? nil : node } }, *pages] }
  ctx = Liquid::Context.new(values, {}, { offline_reads: state })
  out = Liquid::Template.parse(SOURCE.fetch("script"), error_mode: :strict).render!(ctx)
  @queries = state[:queries]
  out.lines.map(&:strip).reject(&:empty?).map { |line| JSON.parse(line) }
end

def check(name, pages = [], expected: [], error: false, queries: nil, **options)
  results = render_task(pages, **options)
  types = results.filter_map { |row| row.dig("action", "type") }
  raise [name, results].inspect unless types == expected && results.any? { |row| row.key?("error") } == error && (queries.nil? || @queries.size == queries)

  puts "#{name} passed"
  results
end

pause = { "deactivate_at_threshold__boolean" => true }
mail = ["email"]
check("unrelated order", trigger: "OTHER", queries: 0)
check("invalid code", opts: { "discount_code__required" => "Bad code!" }, queries: 0, error: true)
check("reversed levels", opts: { "alert_at_percent__number_required" => "96" }, queries: 0, error: true)
check("waiting for first publication", missing: true, queries: 1)
check("wrong Function", owner: "other", opts: pause, error: true, queries: 1)
check("shared code", codes: ["SALE", "OTHER"], opts: pause, error: true)
check("expired campaign", status: "EXPIRED", queries: 1, opts: pause)
check("unsupported duration", start: (Time.now.utc - 60 * 86400).iso8601, opts: pause, error: true)
check("below threshold, ignoring cancelled, test and stacked discounts", [order_page("79.99")], opts: pause)
check("exact native alert threshold", [order_page("80")], app: false, expected: mail)
check("pause disabled by default", [order_page("98")], expected: mail)
check("mismatched currency", [order_page("96", more: true), order_page("2", currency: "CAD")], opts: pause, error: true)
check("truncated items", [order_page("95", truncated: true)], opts: pause, error: true)
check("truncated orders", Array.new(50) { order_page("2", more: true) }, opts: pause, error: true, queries: 51)
check("missing page data", [{}], opts: pause, error: true)
cart = order_page("75.25")
row = cart["data"]["orders"]["nodes"].first
row["shippingLines"]["nodes"] = order_page("4.75").dig("data", "orders", "nodes", 0, "lineItems", "nodes")
r = check("count shipping plus line", [cart], expected: mail)
key = r.last.dig("action", "meta", "budget_alert_key")
raise "Missing cache key" if key.to_s.empty?

check("suppress recent threshold email", [cart], cache: { key => true })
r = check("paginated pause requested exactly at 95%", [order_page("94.99", more: true), order_page("0.01")], opts: pause, expected: ["shopify", "email"], queries: 3)
raise unless r.first.dig("log", "spend") == 95 && @queries.last.include?("after1")

check("successful email suppresses future alerts", callback: { "type" => "email", "run" => { "ok" => true }, "meta" => { "budget_alert_key" => key } }, expected: ["cache"], queries: 0)
check("failed email leaves the notification retryable", callback: { "type" => "email", "run" => { "ok" => false }, "meta" => { "budget_alert_key" => key } }, queries: 0)
r = check("no pause in alert-only preview", [order_page], preview: true, expected: mail)
raise unless r.last.dig("action", "options", "to") == "ops@example.com" && r.last.dig("action", "options", "subject").start_with?("SALE")

check("preview pause after opt-in", [order_page], preview: true, opts: pause, expected: ["shopify", "email"])
["lineItems", "shippingLines"].each do |connection|
  first = order_page("79")
  row = first.dig("data", "orders", "nodes", 0)
  row["id"] = "gid://shopify/Order/123"
  row[connection]["pageInfo"] = { "hasNextPage" => true, "endCursor" => "next" }
  following = { "data" => { "order" => { "more" => order_page("2").dig("data", "orders", "nodes", 0, "lineItems") } } }
  r = check("include additional #{connection} before deciding", [first, following], expected: mail, queries: 3)
  raise unless r.first.dig("log", "spend") == 81 && @queries.last.include?("more: #{connection}")
end
