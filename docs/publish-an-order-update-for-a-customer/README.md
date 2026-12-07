# Publish an order update for a customer

Tags: Metafields, Orders

Publish a customer-visible message on an order, and let the customer ask a question about it using a Mechanic information block.

* View in the task library: [tasks.mechanic.dev/publish-an-order-update-for-a-customer](https://tasks.mechanic.dev/publish-an-order-update-for-a-customer)
* Task JSON, for direct import: [task.json](../../tasks/publish-an-order-update-for-a-customer.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "metafield_namespace__required": "custom",
  "metafield_key__required": "mechanic_customer_update",
  "question_event_topic__required": "user/order_update/question",
  "order_id__userform": null,
  "message__multiline_userform": null
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
mechanic/user/form
{{ options.question_event_topic__required }}
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Publish a customer-visible message on an order, and let the customer ask a question about it using a Mechanic information block.

## Set up

1. In Forms → Order status, use **Order update and question**. It reads the order text metafield `custom.mechanic_customer_update` and opens a short question form.
2. Add this task and use the same metafield namespace/key and question event topic (`user/order_update/question`). Enable the task and approve its Shopify access. No email approval is needed.
3. Publish the form and add it to the order page in Shopify’s checkout and accounts editor. Copy its Form ID into the block. You can also use a named order action.
4. Run this task in Mechanic. Enter the numeric Shopify order ID (not its order number) and the message the customer should see. Wait for its Shopify action to succeed, then reopen or refresh that customer’s order page.

The block stays hidden until the metafield contains text. The customer must be signed in and own the order. Write only information intended for that customer to read. The task updates the chosen metafield; it does not send an email, change fulfillment, or modify order pricing.

## Customer questions

Questions create ordinary events on the configured topic. This task checks that the order still belongs to the submitting customer and logs the question in its task run. Review it in Mechanic, then run the task again to publish a revised message. Questions do not overwrite the public message. Subscribe another task to the same topic to notify your team or send the request to another service.

Updates run asynchronously. The page reads the latest stored message when it loads; it does not wait for task execution or refresh automatically. This starter keeps one current message, not a conversation or request-history interface.

## Test the workflow

Use a test order with a customer. Publish “Your proof is ready,” check the page, submit a question, verify the ordinary event/task log, then publish “Your revised proof is ready” and refresh. Check another customer cannot read the first customer’s order. Remove the metafield value to hide the block. Existing metafield definitions must use single-line or multi-line text; the task preserves that type.

See [Customer account and order information](https://learn.mechanic.dev/core/forms-overview/account-information) for the full setup guide.


## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/publish-an-order-update-for-a-customer), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/publish-an-order-update-for-a-customer.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Submit your [task requests](https://mechanic.canny.io/task-requests) for consideration by the Mechanic community, and they may be chosen for development and inclusion in the [task library](https://tasks.mechanic.dev/)!
