# Auto-tag orders with mismatching billing and shipping addresses

Tags: Address, Auto-Tag, Risk, Shipping

Useful for flagging orders for manual follow-up, for stores that see fraudulent activity in which billing and shipping address are not the same.

* View in the task library: [tasks.mechanic.dev/auto-tag-orders-with-mismatching-billing-and-shipping-addresses](https://tasks.mechanic.dev/auto-tag-orders-with-mismatching-billing-and-shipping-addresses)
* Task JSON, for direct import: [task.json](../../tasks/auto-tag-orders-with-mismatching-billing-and-shipping-addresses.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "order_tag_to_add__required": null
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
shopify/orders/create
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Useful for flagging orders for manual follow-up, for stores that see fraudulent activity in which billing and shipping address are not the same.

This task auto-tags orders, as they're created, if their billing and shipping addresses do not match. It ignores orders that do not have a billing address, or that do not have a shipping address.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/auto-tag-orders-with-mismatching-billing-and-shipping-addresses), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/auto-tag-orders-with-mismatching-billing-and-shipping-addresses.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Email the Mechanic team](mailto:team@usemechanic.com?subject=Mechanic%20task%20request) with an example of what should start the task and what it should do.
