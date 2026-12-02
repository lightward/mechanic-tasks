# frozen_string_literal: true

# From a configured mechanic-api checkout:
# RAILS_ENV=test bundle exec ruby /path/to/stock-by-location.rb
# Pass a baseline task JSON export to also compare and benchmark both versions.
require 'json'
require File.expand_path('config/environment', Dir.pwd)

def load_task(path)
  JSON.parse(File.read(path))
end

def render_task(template, rows, options, topic: 'mechanic/shopify/bulk_operation', preview: false)
  inputs = {
    'event' => {'topic' => topic, 'preview' => preview},
    'options' => options,
    'bulkOperation' => {
      'objects' => Mechanic::Liquid::Drops::BulkOperationObjectsDrop.new_with_context(Liquid::Context.new, rows),
    },
  }
  output = template.render!(inputs)
  output.lines.reject { |line| line.strip.empty? }.map { |line| JSON.parse(line) }
end

def product(id, tags = [])
  {'__typename' => 'Product', 'id' => "gid://shopify/Product/#{id}", 'tags' => tags}
end

def variant(product_id, id)
  {'__typename' => 'ProductVariant', 'id' => "gid://shopify/ProductVariant/#{id}", '__parentId' => "gid://shopify/Product/#{product_id}"}
end

def level(variant_id, location, quantity)
  {
    '__typename' => 'InventoryLevel', '__parentId' => "gid://shopify/ProductVariant/#{variant_id}",
    'location' => {'legacyResourceId' => location.to_s}, 'quantities' => [{'name' => 'available', 'quantity' => quantity}],
  }
end

def catalog(count, seed)
  random = Random.new(seed)
  (1..count).flat_map do |id|
    tags = ['unrelated', 'location-1-instock', 'location-2-outofstock'].select { random.rand(2).zero? }
    [product(id, tags)] + (0..2).flat_map do |v|
      key = id * 3 + v
      [variant(id, key)] + (1..4).map { |loc| level(key, loc, random.rand(-2..2)) }
    end
  end.shuffle(random: random)
end

task = load_task(File.expand_path('../tasks/tag-products-as-in-or-out-of-stock-by-location-id.json', __dir__))
template = Liquid::Template.parse(task.fetch('script'))
options = task.fetch('options')
# Visit location 2 before 1 via the first variant, even though the second
# variant's level appears first in the file. Positive wins in either order.
rows = [
  level(12, 1, 3), product(1, %w[location-1-outofstock location-2-outofstock location-3-instock unrelated]),
  variant(1, 11), level(11, 2, 1), level(11, 1, 0), level(11, 3, -1), variant(1, 12), level(12, 2, -2),
  level(12, 3, 0), product(2, ['location-4-instock']), variant(2, 21), level(21, 4, 1),
  product(3), variant(3, 31), product(4), level(999, 5, 1), variant(999, 41), level(41, 6, 1),
]
actions = render_task(template, rows, options)
raise 'expected one Shopify action' unless actions.size == 1 && actions.first.dig('action', 'type') == 'shopify'
fields = GraphQL.parse(actions.first.dig('action', 'options')).definitions.first.selections
actual = fields.map { |f| [f.name, f.arguments.to_h { |arg| [arg.name, arg.value] }] }
expected = [
  ['tagsAdd', {'id' => product(1)['id'], 'tags' => %w[location-2-instock location-1-instock location-3-outofstock]}],
  ['tagsRemove', {'id' => product(1)['id'], 'tags' => %w[location-2-outofstock location-1-outofstock location-3-instock]}],
]
raise "unexpected tag mutations: #{actual.inspect}" unless actual == expected
raise 'empty result emitted an action' unless render_task(template, [], options).empty?
puts 'Exact expected mutations and empty result passed.'
exit if ARGV.empty?

original = load_task(ARGV.fetch(0))
raise 'non-script fields differ' unless task.except('script') == original.except('script')
baseline = Liquid::Template.parse(original.fetch('script'))
variants = [
  options,
  options.merge('tag_prefix_when_in_stock' => '', 'tag_suffix_when_out_of_stock' => ''),
  options.merge('tag_prefix_when_in_stock' => '在庫 " ✓ ', 'tag_suffix_when_out_of_stock' => '/sold'),
  options.merge('tag_prefix_when_in_stock' => '', 'tag_suffix_when_in_stock' => ''),
  options.merge('tag_prefix_when_out_of_stock' => '', 'tag_suffix_when_out_of_stock' => ''),
]
compare = lambda do |data, config, **args|
  raise 'full output objects differ' unless render_task(template, data, config, **args) == render_task(baseline, data, config, **args)
end
variants.each do |config|
  compare.call(rows, config)
  32.times { |seed| compare.call(catalog(seed % 12, seed), config) }
  %w[mechanic/user/trigger mechanic/scheduler/daily mechanic/scheduler/hourly mechanic/shopify/bulk_operation].each do |topic|
    compare.call([], config, topic: topic, preview: true)
  end
end
puts '185 baseline comparisons passed (165 callbacks, 20 previews).'

[120, 600].each do |count|
  data = catalog(count, 610)
  times = [[], []]
  expected_actions = nil
  3.times do |trial|
    order = trial.even? ? [0, 1] : [1, 0]
    order.each do |i|
      GC.start
      start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      result = render_task([baseline, template].fetch(i), data, options)
      times[i] << Process.clock_gettime(Process::CLOCK_MONOTONIC) - start
      expected_actions ||= result
      raise 'benchmark actions differ' unless result == expected_actions
    end
  end
  medians = times.map { |samples| samples.sort.fetch(1) }
  puts format('%d products, %d rows, %d identical actions: median %.3fs -> %.3fs (%.1fx)',
    count, data.size, expected_actions.size, *medians, medians.first / medians.last)
end
