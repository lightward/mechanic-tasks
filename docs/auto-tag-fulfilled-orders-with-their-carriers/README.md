# Auto-tag fulfilled orders with their carriers

Tags: Auto-Tag, Fulfillment, Orders, Shipping

When an order is fulfilled, this task will scan the tracking information for each fulfillment. The name of each tracking company on file – i.e. the fulfillment carrier – will then be added to the order as a tag.

* View in the task library: [tasks.mechanic.dev/auto-tag-fulfilled-orders-with-their-carriers](https://tasks.mechanic.dev/auto-tag-fulfilled-orders-with-their-carriers)
* Task JSON, for direct import: [task.json](../../tasks/auto-tag-fulfilled-orders-with-their-carriers.json)
* Preview task code: [script.liquid](./script.liquid)

## Subscriptions

```liquid
shopify/orders/fulfilled
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

When an order is fulfilled, this task will scan the tracking information for each fulfillment. The name of each tracking company on file – i.e. the fulfillment carrier – will then be added to the order as a tag.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/auto-tag-fulfilled-orders-with-their-carriers), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/auto-tag-fulfilled-orders-with-their-carriers.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Email the Mechanic team](mailto:team@usemechanic.com?subject=Mechanic%20task%20request) with an example of what should start the task and what it should do.
