# Auto-tag new orders with product SKUs

Tags: Auto-Tag, Orders

This task watches for new orders, and tags each order with all line item SKUs found in that order.

* View in the task library: [tasks.mechanic.dev/auto-tag-new-orders-with-product-skus](https://tasks.mechanic.dev/auto-tag-new-orders-with-product-skus)
* Task JSON, for direct import: [task.json](../../tasks/auto-tag-new-orders-with-product-skus.json)
* Preview task code: [script.liquid](./script.liquid)

## Subscriptions

```liquid
shopify/orders/create
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

This task watches for new orders, and tags each order with all line item SKUs found in that order.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/auto-tag-new-orders-with-product-skus), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/auto-tag-new-orders-with-product-skus.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Email the Mechanic team](mailto:team@usemechanic.com?subject=Mechanic%20task%20request) with an example of what should start the task and what it should do.
