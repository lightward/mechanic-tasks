# Auto-add phone numbers to unfulfilled orders, when the customer is updated

Tags: Customers, Fulfillment

When a customer update occurs, if the customer has a phone number on file, this task will look for unshipped or partially shipped orders that don't yet have a phone number on file, and will add the customer's phone number to those orders.

* View in the task library: [tasks.mechanic.dev/auto-add-phone-numbers-to-unfulfilled-orders-when-the-customer-is-updated](https://tasks.mechanic.dev/auto-add-phone-numbers-to-unfulfilled-orders-when-the-customer-is-updated)
* Task JSON, for direct import: [task.json](../../tasks/auto-add-phone-numbers-to-unfulfilled-orders-when-the-customer-is-updated.json)
* Preview task code: [script.liquid](./script.liquid)

## Subscriptions

```liquid
shopify/customers/update
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

When a customer update occurs, if the customer has a phone number on file, this task will look for unshipped or partially shipped orders that don't yet have a phone number on file, and will add the customer's phone number to those orders.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/auto-add-phone-numbers-to-unfulfilled-orders-when-the-customer-is-updated), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/auto-add-phone-numbers-to-unfulfilled-orders-when-the-customer-is-updated.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Email the Mechanic team](mailto:team@usemechanic.com?subject=Mechanic%20task%20request) with an example of what should start the task and what it should do.
