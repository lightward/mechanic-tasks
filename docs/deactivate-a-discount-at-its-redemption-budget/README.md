# Deactivate a discount at its redemption budget

Tags: Alert, Discounts, Email, Schedule

Use this task to give a discount code or automatic discount a total budget. The task adds up the discount value given on orders (not counting canceled orders), emails a warning when the total reaches a percentage you choose, and deactivates the discount when the total reaches a set portion of the budget.

* View in the task library: [tasks.mechanic.dev/deactivate-a-discount-at-its-redemption-budget](https://tasks.mechanic.dev/deactivate-a-discount-at-its-redemption-budget)
* Task JSON, for direct import: [task.json](../../tasks/deactivate-a-discount-at-its-redemption-budget.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "run_frequency__select_o1_daily_o2_hourly_o3_10_minutes": "daily",
  "discount_type__select_o1_code_o2_automatic": "code",
  "discount_code": null,
  "automatic_discount_title": null,
  "discount_budget__number_required": null,
  "budget_start_date__date": null,
  "deactivate_at_percent_of_budget__number_required": "95",
  "warning_at_percent_of_budget__number": "80",
  "notification_email_recipients__email_array_required": null,
  "watched_tag": "budget-watched",
  "exhausted_tag": "budget-exhausted",
  "allow_deactivating_app_owned_discounts__boolean": false,
  "warning_email_subject__required": "Discount DISCOUNT_CODE is at PERCENT_USED% of its budget",
  "warning_email_body__multiline_required": "Hello,\n\nThe discount DISCOUNT_NAME has given away REDEEMED_AMOUNT of its BUDGET_AMOUNT budget (PERCENT_USED%) across ORDER_COUNT order(s) since START_DATE. It will be deactivated when it reaches the task's deactivation threshold.\n\nThanks,\n{{ shop.name }}",
  "deactivation_email_subject__required": "Discount DISCOUNT_CODE reached its budget and was deactivated",
  "deactivation_email_body__multiline_required": "Hello,\n\nThe discount DISCOUNT_NAME has given away REDEEMED_AMOUNT of its BUDGET_AMOUNT budget (PERCENT_USED%) across ORDER_COUNT order(s) since START_DATE and has been deactivated.\n\nThanks,\n{{ shop.name }}"
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
{% if options.run_frequency__select_o1_daily_o2_hourly_o3_10_minutes == "hourly" %}
  mechanic/scheduler/hourly
{% elsif options.run_frequency__select_o1_daily_o2_hourly_o3_10_minutes == "10_minutes" %}
  mechanic/scheduler/10min
{% else %}
  mechanic/scheduler/daily
{% endif %}
mechanic/actions/perform
mechanic/user/trigger
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Use this task to give a discount code or automatic discount a total budget. The task adds up the discount value given on orders (not counting canceled orders), emails a warning when the total reaches a percentage you choose, and deactivates the discount when the total reaches a set portion of the budget.

This task runs on the schedule you choose (daily by default) and can also be run manually at any time.

### How it works

1. The task looks up the discount you choose and totals the discount value given away since the start date.
2. When the total reaches your warning percentage, it sends a warning email (once).
3. When the total reaches your deactivation percentage, it deactivates the discount, adds the exhausted tag to the discount, saves a summary on the discount, and sends a notification email.

The task remembers what it has done on the discount itself, using a metafield and the tags you configure. That lets it avoid sending the same warning every day and keeps a record of the final total.

### Setup

- **Discount type and code or title:** choose whether to watch a discount code or an automatic discount. For automatic discounts, enter the exact title from your discount list.
- **Discount budget:** the total discount value you want to give away, in your store's currency.
- **Run frequency:** how often the task checks the discount: daily (default), hourly, or every 10 minutes.
- **Budget start date (optional):** leave blank to count from the discount's start date. Note that this is only a default: if you pause and restart (or recreate) a discount, Shopify can change its start date, which resets the budget count. Set an explicit start date if you want a fixed counting window. Discounts created with Shopify Functions (including discounts created by Mechanic) may not have a start date, so they need this field.
- **Deactivate at percent of budget:** default 95%. Keeping a little headroom is intentional: Shopify's reporting data can take a few minutes to catch up, so the last order or two can go slightly past the budget.
- **Warning at percent of budget:** default 80%. Enter 0 to turn off the warning email.
- **Notification email recipients:** one or more addresses to email.
- **Tags:** the watched tag (default `budget-watched`) is added to the discount when the task starts tracking it, and the exhausted tag (default `budget-exhausted`) is added when the discount is deactivated. Leave either blank to skip that tag.
- **Allow deactivating app owned discounts:** off by default. When off, the task still sends a notice when an app-managed discount reaches its budget, but leaves the discount alone.

### Email placeholders

You can use these placeholders in the warning and deactivation email subject and body:

- `DISCOUNT_NAME` - the discount title
- `DISCOUNT_CODE` - the discount code, or the title for automatic discounts
- `BUDGET_AMOUNT` - the configured budget
- `REDEEMED_AMOUNT` - the discount value given away so far
- `REMAINING_AMOUNT` - the budget left (not below zero)
- `PERCENT_USED` - the percentage of the budget used
- `ORDER_COUNT` - the number of orders with the discount
- `START_DATE` - the date the count starts from

You can also use standard Liquid values such as `{{ shop.name }}`.

### Notes

- Shopify's reporting data can lag behind by a few minutes, so the task is a guardrail rather than an exact ledger. Using a deactivation percentage below 100% leaves room for that delay.
- The budget total is Shopify Analytics' applied-discount figure for the discount on non-canceled orders. It counts the discount as given: returns and refunds don't reduce it (Shopify tracks those separately as sales reversals), and discounts on exchange orders count like any other order. If you edit an order and Shopify recalculates its discount, the updated amount appears in the total once Shopify's reporting data catches up.
- Deactivating is one-way: the task never reactivates a discount. To watch a reactivated discount again after raising the budget, clear the task's saved data on the discount (metafield `mechanic.discount_budget`) and the exhausted tag.
- The task cannot see discounts used before your start date; set the start date if you need a different window.
- Automatic discounts are found by exact title; if two automatic discounts share the same title, the task uses the first active one.
- Multi-code discounts are supported: all codes on the same discount share the same budget, and you can enter any one of its codes in the task settings.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/deactivate-a-discount-at-its-redemption-budget), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/deactivate-a-discount-at-its-redemption-budget.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Submit your [task requests](https://mechanic.canny.io/task-requests) for consideration by the Mechanic community, and they may be chosen for development and inclusion in the [task library](https://tasks.mechanic.dev/)!
