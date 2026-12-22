# Mark automatic discount changes on Shopify Analytics charts

Tags: Analytics, Discounts, Schedule, Timeline

See when an automatic offer starts, ends or changes. A change in the free shipping minimum, for instance, can help explain a shift in average order value.

* View in the task library: [tasks.mechanic.dev/mark-automatic-discount-changes-on-shopify-analytics-charts](https://tasks.mechanic.dev/mark-automatic-discount-changes-on-shopify-analytics-charts)
* Task JSON, for direct import: [task.json](../../tasks/mark-automatic-discount-changes-on-shopify-analytics-charts.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "automatic_discount_id__required": null
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
mechanic/scheduler/hourly
mechanic/actions/perform
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

See when an automatic offer starts, ends or changes. A change in the free shipping minimum, for instance, can help explain a shift in average order value.

Enter the numeric ID from the end of the discount’s Shopify admin URL. Choose one automatic amount off, Buy X Get Y or free shipping discount per task. Mechanic checks the offer every hour and records changes to its active status or Shopify’s public summary. The title and summary are visible on the chart. Keep them free of private information.

The first check sets a baseline. A missing or deleted discount cannot confirm an end. App-defined discounts and codes are skipped. Changes between checks can be missed. After 60 days without checks or a cache clear, the next check sets a fresh baseline.

Use Shopify API 2026-10 or later. Annotation access includes reading staff notes. In a time-based Shopify report, turn on **Show annotations** and include **Apps**. Only the creating app can remove its markers. Check the chart before retrying an uncertain write.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/mark-automatic-discount-changes-on-shopify-analytics-charts), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/mark-automatic-discount-changes-on-shopify-analytics-charts.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Request a library task](https://mechanic.dev/feedback/?type=task-request) with an example of what should start the task and what it should do.
