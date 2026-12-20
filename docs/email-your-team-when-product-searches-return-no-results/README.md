# Email your team when product searches return no results

Tags: Alert, Analytics, Email, ShopifyQL

Find out what shoppers are looking for but can’t find. Get an email with up to five repeated search terms when 25 product searches return no results in a day.

* View in the task library: [tasks.mechanic.dev/email-your-team-when-product-searches-return-no-results](https://tasks.mechanic.dev/email-your-team-when-product-searches-return-no-results)
* [View the task JSON](../../tasks/email-your-team-when-product-searches-return-no-results.json). Install through the library to set up ShopifyQL events.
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
user/searches/no_product_results
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Find out what shoppers are looking for but can’t find. Get an email with up to five repeated search terms when 25 product searches return no results in a day.

For example, if shoppers search for “weekender” and your store calls it a “travel bag”, you could add a search synonym to help them find it.

## Setup

Use **Try this task** in the Mechanic task library to install the task with its [ShopifyQL event](https://learn.mechanic.dev/platform/events/shopifyql).

1. Choose the number of product searches with no results that should trigger the task. Select **Create event with task**, or reuse a compatible event to keep its current threshold.
2. Enter one or more team email addresses. Mechanic sends a separate message to each recipient. Your store needs [email approval](https://learn.mechanic.dev/platform/email).
3. Review the preview with sample data, save the task, and enable it when you’re ready. Approve access to Shopify reports if prompted.

## When it runs

Mechanic normally checks Shopify Analytics every 10 minutes while this task is enabled. The first reading that meets or exceeds your threshold triggers the task, even if you just enabled it. It resets at midnight in your store’s time zone. Shopify Analytics can take time to update.

To change the threshold or see the last check, open **Settings → ShopifyQL events**. Changing a shared event affects every task that uses it.

## What’s in the email

The count includes all product searches that returned no results that day up to the check. The task looks at the five most frequent search terms used at least three times. It skips long phrases and likely contact details or links. If no terms qualify, you’ll still get the count.

Search terms come from shoppers and can contain personal information. Only send these emails to people who should see that information.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/email-your-team-when-product-searches-return-no-results), and use the "Try this task" button. The library lets you create or reuse the [ShopifyQL events](https://learn.mechanic.dev/platform/events/shopifyql) this task needs. Importing JSON alone skips event setup.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Request a library task](https://mechanic.dev/feedback/?type=task-request) with an example of what should start the task and what it should do.
