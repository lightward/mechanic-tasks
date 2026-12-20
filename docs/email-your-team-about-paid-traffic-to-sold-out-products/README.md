# Email your team about paid traffic to sold-out products

Tags: Alert, Analytics, Email, ShopifyQL

See which sold-out products are still getting paid traffic. After 500 paid visits in a day, get an email with product links and visit counts if any of the top product landing pages lead to sold-out items.

* View in the task library: [tasks.mechanic.dev/email-your-team-about-paid-traffic-to-sold-out-products](https://tasks.mechanic.dev/email-your-team-about-paid-traffic-to-sold-out-products)
* [View the task JSON](../../tasks/email-your-team-about-paid-traffic-to-sold-out-products.json). Install through the library to set up ShopifyQL events.
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "email_recipients__email_array_required": []
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
user/traffic/paid_sessions
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

See which sold-out products are still getting paid traffic. After 500 paid visits in a day, get an email with product links and visit counts if any of the top product landing pages lead to sold-out items.

For example, 83 visits from ads might have started on a bag that’s now sold out. You can point those ads to another bag while you wait for more stock.

## Setup

Use **Try this task** in the Mechanic task library to install the task with its [ShopifyQL event](https://learn.mechanic.dev/platform/events/shopifyql).

1. Choose the number of paid visits to your store that should trigger the task. Select **Create event with task**, or reuse a compatible event to keep its current threshold.
2. Enter one or more team email addresses. Mechanic sends a separate message to each recipient. Your store needs [email approval](https://learn.mechanic.dev/platform/email).
3. Review the preview with sample data, save the task, and enable it when you’re ready. Approve access to Shopify reports and products if prompted.

## When it runs

Mechanic normally checks Shopify Analytics every 10 minutes while this task is enabled. The first reading that meets or exceeds your threshold triggers the task, even if you just enabled it. It resets at midnight in your store’s time zone. Shopify Analytics can take time to update.

To change the threshold or see the last check, open **Settings → ShopifyQL events**. Changing a shared event affects every task that uses it.

## What gets checked

The threshold counts all online store sessions Shopify classifies as paid, across campaigns and landing pages. The task looks at the 20 product page paths where the most paid visits started that day. It combines visits to the same product across those paths.

The email includes only active products published to the online store with no variants currently available for sale. A variant that can still be ordered counts as available. Deleted products, old URLs that no longer match a product, and unpublished products are skipped.

If nothing qualifies, you won’t get an email. The task checks once on the day you reach the threshold. It can’t tell whether a product was sold out when someone visited, or whether availability differs by market. Your ads and products stay unchanged.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/email-your-team-about-paid-traffic-to-sold-out-products), and use the "Try this task" button. The library lets you create or reuse the [ShopifyQL events](https://learn.mechanic.dev/platform/events/shopifyql) this task needs. Importing JSON alone skips event setup.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Request a library task](https://mechanic.dev/feedback/?type=task-request) with an example of what should start the task and what it should do.
