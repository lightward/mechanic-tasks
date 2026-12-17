# Set a default tracking number for new fulfillments

Tags: Fulfillment, Shipping, Tracking

This task is here to illustrate managing tracking numbers. If a default tracking number is right for your orders, you can use this task to make sure that one is added the instant a fulfillment is created.

* View in the task library: [tasks.mechanic.dev/set-a-default-tracking-number-for-new-fulfillments](https://tasks.mechanic.dev/set-a-default-tracking-number-for-new-fulfillments)
* Task JSON, for direct import: [task.json](../../tasks/set-a-default-tracking-number-for-new-fulfillments.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "default_tracking_number__required": null,
  "notify_customer__boolean": false
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
shopify/fulfillments/create
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

This task is here to illustrate managing tracking numbers. If a default tracking number is right for your orders, you can use this task to make sure that one is added the instant a fulfillment is created.

Optionally, you can notify the customer when the tracking number is set.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/set-a-default-tracking-number-for-new-fulfillments), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/set-a-default-tracking-number-for-new-fulfillments.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Email the Mechanic team](mailto:team@usemechanic.com?subject=Mechanic%20task%20request) with an example of what should start the task and what it should do.
