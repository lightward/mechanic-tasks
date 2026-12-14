# Monitor a discount code budget

Tags: Alert, Discounts, Email, Orders

Track how much a single discount code has given away in shop currency. Notify your team at two budget thresholds and optionally deactivate the discount at the higher one.

* View in the task library: [tasks.mechanic.dev/monitor-a-discount-code-budget](https://tasks.mechanic.dev/monitor-a-discount-code-budget)
* Task JSON, for direct import: [task.json](../../tasks/monitor-a-discount-code-budget.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "alert_at_percent__number_required": "80",
  "budget__number_required": null,
  "deactivate_at_threshold__boolean": false,
  "discount_code__required": "",
  "email_recipients__email_array_required": [],
  "mechanic_function_id": "",
  "pause_at_percent__number_required": "95"
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
shopify/orders/create
mechanic/scheduler/hourly
mechanic/user/trigger
mechanic/actions/perform
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Track how much a single discount code has given away in shop currency. Notify your team at two budget thresholds and optionally deactivate the discount at the higher one.

Use this task for a short, low-volume promotion with a new, unique code. For a Mechanic code discount, enter the Function draft ID and keep it in sync with the code. For a native Shopify amount-off discount, leave Mechanic Function ID blank. Use only letters, digits, hyphens and underscores, up to 64 characters. Automatic, shared, reused and third-party codes are unsupported.

Enter a budget in shop currency, choose recipients and check that email sending is approved. Defaults are 80% and 95%. Deactivation is off by default. Review a manual run in the task logs before enabling deactivation. Running manually uses the same settings and can pause the discount. The preview uses sample spending and requests a pause only if you turn it on. A pause email reports the request only. Verify the action result and discount in Shopify.

The task checks matching order creation events, hourly and on demand. It sums this code's line and shipping allocations from the current campaign start across non-test, non-cancelled orders, regardless of payment status. Refunds do not replenish the budget. Successful email actions suppress another alert for roughly 24 hours for the same threshold and recipient. Concurrent runs can duplicate emails. Checkouts, order indexing and task processing can all lag. Leave headroom because spending can exceed the budget. The task never reactivates a discount.

Each check scans up to 250 matching orders. Use campaigns lasting at most 59 days. Larger orders share a limit of 20 extra pages of 50 items or shipping lines per scan. If a scan exceeds those limits it stops with a task error and leaves the discount alone. Monitor task errors. Use the Mechanic app's Shopify access so it can verify Function ownership. If no matching code exists yet, a connected task waits for publication.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/monitor-a-discount-code-budget), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/monitor-a-discount-code-budget.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Submit your [task requests](https://mechanic.canny.io/task-requests) for consideration by the Mechanic community, and they may be chosen for development and inclusion in the [task library](https://tasks.mechanic.dev/)!
