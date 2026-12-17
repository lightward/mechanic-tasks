# Auto-tag orders by financial status

Tags: Auto-Tag, Financial Status, Orders

This task watches new and updated orders, and updates their tags according to their financial status.

* View in the task library: [tasks.mechanic.dev/auto-tag-orders-by-financial-status](https://tasks.mechanic.dev/auto-tag-orders-by-financial-status)
* Task JSON, for direct import: [task.json](../../tasks/auto-tag-orders-by-financial-status.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "financial_statuses_and_tags__required_keyval": {
    "pending": "payment-pending",
    "authorized": "",
    "partially_paid": "",
    "paid": "",
    "partially_refunded": "",
    "refunded": "",
    "voided": ""
  },
  "remove_outdated_financial_status_tags__boolean": true
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
shopify/orders/updated
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

This task watches new and updated orders, and updates their tags according to their financial status.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/auto-tag-orders-by-financial-status), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/auto-tag-orders-by-financial-status.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Email the Mechanic team](mailto:team@usemechanic.com?subject=Mechanic%20task%20request) with an example of what should start the task and what it should do.
