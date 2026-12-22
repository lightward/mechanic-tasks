# Mark bestseller stockouts on Shopify Analytics charts

Tags: Analytics, Out of Stock, Products, Schedule, ShopifyQL, Timeline

See when one of your five highest-selling products became unavailable online. The chart shows its share of the previous 30 complete days of store sales and how long it stayed unavailable.

* View in the task library: [tasks.mechanic.dev/mark-bestseller-stockouts-on-shopify-analytics-charts](https://tasks.mechanic.dev/mark-bestseller-stockouts-on-shopify-analytics-charts)
* Task JSON, for direct import: [task.json](../../tasks/mark-bestseller-stockouts-on-shopify-analytics-charts.json)
* Preview task code: [script.liquid](./script.liquid)

## Subscriptions

```liquid
mechanic/scheduler/hourly
mechanic/actions/perform
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

See when one of your five highest-selling products became unavailable online. The chart shows its share of the previous 30 complete days of store sales and how long it stayed unavailable.

Every hour, Mechanic uses ShopifyQL to rank products by total sales. For active products with an online store URL, the task checks all variants until it finds one available for sale. A product that still accepts orders does not count as sold out. Shopify’s availability flag is not specific to a market.

When no variants are available, the task starts a marker, including on the first check. It continues tracking that product even if its sales rank falls. It ends the same marker when a variant becomes available. If the product leaves the online store, the closing note explains that tracking stopped. The task checks up to 2,500 variants per product and skips an inconclusive result.

Requires ShopifyQL report access. The dates come from the hourly checks. Mechanic keeps the Shopify annotation ID in its cache and refreshes it while the period is open. Clearing the cache, pausing for over 60 days, or disabling the task during an open period can leave it open. Check the timeline before restarting.

Use Shopify API 2026-10 or later. Annotation access includes reading staff notes. In a time-based Shopify report, turn on **Show annotations** and include **Apps**. Only the creating app can remove its markers. Check the chart before retrying an uncertain write.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/mark-bestseller-stockouts-on-shopify-analytics-charts), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/mark-bestseller-stockouts-on-shopify-analytics-charts.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Request a library task](https://mechanic.dev/feedback/?type=task-request) with an example of what should start the task and what it should do.
