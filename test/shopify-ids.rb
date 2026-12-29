# frozen_string_literal: true

# Run from a configured mechanic-api checkout with bundle exec ruby /path/to/test/shopify-ids.rb
# Render complete task scripts with synthetic input. No actions are performed.
require File.expand_path("config/environment", Dir.pwd)

module OfflineIdQueries
  def shopify(query)
    @context.registers[:queries] << query
    @context.registers[:responses].shift || raise("Unexpected Shopify read")
  end
end
Liquid::Environment.default.register_filter(OfflineIdQueries)

def render(slug, options, variables, responses: [], queries: [])
  task = JSON.parse(File.read(File.expand_path("../tasks/#{slug}.json", __dir__)))
  inputs = {"event" => {}, "options" => task.fetch("options").merge(options)}.merge(variables)
  context = Liquid::Context.new(inputs, {}, {queries: queries, responses: responses})
  Liquid::Template.parse(task.fetch("script"), error_mode: :strict).render!(context)
end

def check(label, actual, expected)
  raise "#{label} expected #{expected.inspect}, got #{actual.inspect}" unless actual == expected
  puts "PASS #{label}"
end

def actions(output)
  raise output if output.include?('"error":')
  output.scan(/"action"\s*:\s*\{\s*"type"\s*:\s*"([^"]+)"/).flatten
end

def purchase(items, target)
  options = {
    "purchase_minimum__number_required" => 1,
    "purchase_maximum__number_required" => 2,
    "evaluate_purchase_thresholds_by_number_of_orders__boolean" => true,
    "only_count_this_product_id__number" => target,
    "customer_tag_to_apply__required" => "buyer",
  }
  customer = {"tags" => "", "admin_graphql_api_id" => "gid://shopify/Customer/42",
              "orders" => {"any" => [{"line_items" => items}]}}
  render("auto-tag-customers-within-a-purchase-range", options, {"order" => {"customer" => customer}})
end

target = 9_007_199_254_740_993
[target, target.to_s, target - 1, "0#{target}", "#{target}-X", "993", nil].each do |id|
  hit = [target, target.to_s].include?(id)
  items = [nil, id, id].map { |value| {"variant_id" => value, "product_id" => value} }

  variant = render("email-when-variant-purchased", {"variant_id__number_required" => target},
                   {"order" => {"line_items" => items}})
  check("variant #{id.inspect}", actions(variant), hit ? ["email"] : [])

  refund = {"refund_line_items" => items.map { |item| {"line_item" => item} },
            "order" => {"customer" => {"tags" => "buyer", "admin_graphql_api_id" => "gid://shopify/Customer/42"}}}
  untag = render("auto-untag-customers-when-a-certain-product-is-refunded",
                 {"product_ids__number_array_required" => [123, target], "customer_tag_to_remove__required" => "buyer"},
                 {"refund" => refund})
  check("refund #{id.inspect}", actions(untag), hit ? ["shopify"] : [])

  fulfillment = {"status" => "success", "id" => "17", "order_id" => "8",
                 "order" => {"email" => "test@example.com"}, "line_items" => items}
  shipment = render("send-an-email-when-a-specific-product-is-shipped",
                    {"required_product_id__number_required" => target}, {"fulfillment" => fulfillment})
  check("shipment #{id.inspect}", actions(shipment), hit ? %w[email shopify] : [])
  check("purchase range #{id.inspect}", actions(purchase(items, target)), hit ? ["shopify"] : [])
end
check("optional product filter unset", actions(purchase([{"product_id" => "17"}], nil)), ["shopify"])

def scheduled(requested, returned, cancelled)
  render("delete-cancelled-orders-after-48-hours", {}, {
    "event" => {"topic" => "user/orders/delete_cancelled", "data" => {"order_id" => requested}},
    "shop" => {"orders" => {requested => {"id" => returned, "cancelled_at" => cancelled}}},
  })
end

check("same order", actions(scheduled("17", 17, "2027-01-18")), ["shopify"])
check("order name collision", actions(scheduled("17", 900, "2027-01-18")), [])
check("missing order", actions(scheduled("17", nil, "2027-01-18")), [])
check("active order", actions(scheduled("17", "17", nil)), [])

sku = "auto-tag-customers-by-purchased-skus"
topic = "mechanic/shopify/bulk_operation"
options = {"ignore_refunded_purchases__boolean" => true, "test_mode__boolean" => false}
preview = render(sku, options, {"event" => {"topic" => topic, "preview" => true}})
check("SKU refund preview", actions(preview), ["shopify"])
customer = {"id" => "gid://shopify/Customer/42", "__typename" => "Customer", "tags" => []}
order = {"__typename" => "Order", "__parent" => customer, "legacyResourceId" => "17", "displayFinancialStatus" => "REFUNDED"}
line = {"__typename" => "LineItem", "__parent" => order, "sku" => "sample", "quantity" => 1}
collision = render(sku, options, {
  "event" => {"topic" => topic}, "bulkOperation" => {"objects" => [customer, order, line]},
  "shop" => {"orders" => {"17" => {"id" => 900}}},
})
check("SKU refund identity error", collision.include?("Could not verify the order ID"), true)
check("no tag actions for another order", collision.include?('"action"'), false)

%w[auto-tag-orders-with-their-line-item-properties auto-tag-orders-that-contain-subscription-products].each do |slug|
  queries = []
  pages = [true, false].map do |more|
    {"data" => {"orders" => {"pageInfo" => {"hasNextPage" => more},
                             "edges" => [{"cursor" => "opaque-page", "node" => {"lineItems" => {"edges" => []}}}]}}}
  end
  render(slug, {}, {"event" => {"topic" => "mechanic/user/trigger"}}, queries: queries, responses: pages)
  check("#{slug} pages", queries.size, 2)
  check("#{slug} sort", queries.all? { |q| q.match?(/sortKey: PROCESSED_AT\s+reverse: true/) }, true)
  check("#{slug} continuation", queries.last.include?('after: "opaque-page"'), true)
end

queries = []
event = {"topic" => "user/collection_sort/process", "data" => {"cache_key" => "ids", "cache_index" => 0}}
response = {"data" => {"collection" => {"products" => {"nodes" => [], "pageInfo" => {"hasNextPage" => false}}}}}
render("auto-sort-collections-by-product-properties", {"first_variant_property" => "price", "product_property" => nil},
       {"event" => event, "cache" => {"ids" => ["gid://shopify/Collection/17"]}}, queries: queries, responses: [response])
check("first variant uses position", queries.first.include?("variants(first: 1, sortKey: POSITION)"), true)
