# Email your team when mobile checkout conversion drops

Tags: Alert, Analytics, Email, ShopifyQL

Get an email when mobile checkout conversion falls below a percentage you choose. Mechanic checks Shopify Analytics for the last 24 hours and sends one message per drop.

* View in the task library: [tasks.mechanic.dev/email-your-team-when-mobile-checkout-conversion-drops](https://tasks.mechanic.dev/email-your-team-when-mobile-checkout-conversion-drops)
* [View the task JSON](../../tasks/email-your-team-when-mobile-checkout-conversion-drops.json). Install through the library to set up ShopifyQL events.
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
user/checkout/mobile_conversion_low
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Get an email when mobile checkout conversion falls below a percentage you choose. Mechanic checks Shopify Analytics for the last 24 hours and sends one message per drop.

If 100 mobile sessions reached checkout and 60 ended in a purchase, the rate is 60%. If 200 reached checkout and 60 ended in a purchase, it’s 30%. With the default threshold of 40%, that drop would trigger an alert.

## Setup

Use **Try this task** in the Mechanic task library to get the ShopifyQL event along with the task.

1. Enter a percentage such as `40` for 40% and choose **Create event with task**. You can also reuse a compatible [ShopifyQL event](https://learn.mechanic.dev/platform/events/shopifyql). A shared event keeps its existing threshold.
2. Enter one or more email addresses. Each person gets a separate email. You can preview the message before enabling the task. Your store needs [email approval](https://learn.mechanic.dev/platform/email) to send it.
3. Review the preview, save the task, and enable it when you’re ready. Approve access to Shopify reports if prompted.

## When you’ll hear from Mechanic

A new event uses the first reading as a starting point. The task sends a message when the rate goes from at or above the threshold to below it. You’ll only get another alert after the rate recovers and drops again.

Mechanic normally checks every 10 minutes while the task is enabled. Shopify Analytics can take time to update. If there are no mobile checkouts to measure, Mechanic waits for a valid reading. A missing rate won’t count as 0%. On a low-traffic store, a single checkout can change the rate considerably.

To review the last check or change the threshold, open **Settings → ShopifyQL events**. Changes to a shared event affect every task using it.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/email-your-team-when-mobile-checkout-conversion-drops), and use the "Try this task" button. The library lets you create or reuse the [ShopifyQL events](https://learn.mechanic.dev/platform/events/shopifyql) this task needs. Importing JSON alone skips event setup.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Request a library task](https://mechanic.dev/feedback/?type=task-request) with an example of what should start the task and what it should do.
