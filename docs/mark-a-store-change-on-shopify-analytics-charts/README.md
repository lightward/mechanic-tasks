# Mark a store change on Shopify Analytics charts

Tags: Analytics, Custom Webhook, Marketing, Timeline

Mark a change on your charts when you run a form, receive a webhook or hear from another Mechanic task. For example, mark when a partner sends a campaign or the warehouse changes its shipping cutoff.

* View in the task library: [tasks.mechanic.dev/mark-a-store-change-on-shopify-analytics-charts](https://tasks.mechanic.dev/mark-a-store-change-on-shopify-analytics-charts)
* Task JSON, for direct import: [task.json](../../tasks/mark-a-store-change-on-shopify-analytics-charts.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "title__userform": null,
  "description__userform": null
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
mechanic/user/form
user/analytics/annotate
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Mark a change on your charts when you run a form, receive a webhook or hear from another Mechanic task. For example, mark when a partner sends a campaign or the warehouse changes its shipping cutoff.

Run the task and enter a title (up to 75 characters) and optional description (up to 150). The marker uses the time Mechanic received the event. Keep private information out of both fields.

For automation, create a private Mechanic webhook with automatic event data on user/analytics/annotate or send a Mechanic event on that topic after a confirmed change. Send the fields as JSON, for example `{"title":"Spring campaign sent","type":"campaign"}`. Keep the webhook URL secret. Every delivery adds a marker, so deduplicate retries at the source.

Use any app-writable [Shopify annotation type](https://shopify.dev/docs/api/shopifyql/latest/syntax/annotate#annotation-categories-and-types), such as campaign or shipping_promotion. Omit the type for Custom → Other. Send the type alone without its category. Form entries use Other.

Use Shopify API 2026-10 or later. Annotation access includes reading staff notes. In a time-based Shopify report, turn on **Show annotations** and include **Apps**. Only the creating app can remove its markers. Check the chart before retrying an uncertain write.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/mark-a-store-change-on-shopify-analytics-charts), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/mark-a-store-change-on-shopify-analytics-charts.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Request a library task](https://mechanic.dev/feedback/?type=task-request) with an example of what should start the task and what it should do.
