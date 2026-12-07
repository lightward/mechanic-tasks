# Publish an order update for a customer

Tags: Metafields, Orders

Publish a message on a customer’s order page. When they ask a question, get an email and reply from your inbox to publish the next update.

* View in the task library: [tasks.mechanic.dev/publish-an-order-update-for-a-customer](https://tasks.mechanic.dev/publish-an-order-update-for-a-customer)
* Task JSON, for direct import: [task.json](../../tasks/publish-an-order-update-for-a-customer.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "team_email__email_required": null,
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
mechanic/emails/received
mechanic/actions/perform
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Publish a message on a customer’s order page. When they ask a question, get an email and reply from your inbox to publish the next update.

## Set up

1. In Forms → Order status, choose **Order update and question**. It displays the order text metafield `custom.mechanic_customer_update` and opens a short question form.
2. Add this task. Set **Team email** to the inbox that will receive questions and send replies. Keep the metafield namespace/key and question event topic matched to the form (`user/order_update/question` by default). Enable the task, approve its requested Shopify access, and make sure your shop is approved to send email.
3. Publish the form and add it in Shopify’s checkout and accounts editor. Copy its Form ID into the block. The customer must be signed in and own the order.
4. Run the task once with a numeric Shopify order ID (not its order number) and an initial message, such as “Your proof is ready. Let us know if you’d like any changes.” The block appears once that message is saved. Any task or integration can also write this metafield to display an update.

## Answer a question from your inbox

The customer’s question triggers an email to **Team email**. Hit Reply from that same address, write the update above the quoted email, remove your signature, and send. Keep the subject unchanged. Your reply replaces the current order-page message. Mechanic emails you after Shopify saves it; the customer sees the new message when they reload or reopen the page.

Each question email accepts one reply within seven days. Do not forward it: it contains the reference that allows that update. Replies from a different address, automatic responses, expired references, or replies for an order whose customer has changed are ignored or rejected. If someone has updated the message since the question was emailed, your reply will not overwrite their newer update; review it and use **Run task** to publish a replacement.

Mechanic uses the email provider’s extracted plain-text reply. If it is missing, too long, or still contains this starter’s quoted instructions, the task leaves the page unchanged and emails your team. Extraction is best-effort; remove your signature and write only text intended for the customer. Attachments are not published. If an update fails, check the task’s event and action results; no success email is sent until Shopify accepts it.

This starter keeps **one current update**, not a conversation history. It does not email the customer, change fulfillment, or change order pricing. Questions never replace the displayed message. Tasks run asynchronously; the form confirmation means the question was received, not answered.

## Test the workflow

Use a test order and your own team inbox. Publish an initial message, submit a question from that customer’s order page, reply to the email, and refresh the page after receiving the success email. Check that only your answer appears. Check that a later reply to the same question does not replace it, and that another customer cannot read the order. Remove the metafield value to hide the block.

Existing metafield definitions must use single-line or multi-line text. The task preserves that type; use multi-line text for replies containing paragraphs. Keep **Run actions in sequence** and **Halt action runs on error** enabled: reply details must be saved before sending a question email, and publishing must succeed before sending confirmation.

See [Customer account and order information](https://learn.mechanic.dev/core/forms-overview/account-information) for block setup and other ways to update the displayed content.


## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/publish-an-order-update-for-a-customer), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/publish-an-order-update-for-a-customer.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Submit your [task requests](https://mechanic.canny.io/task-requests) for consideration by the Mechanic community, and they may be chosen for development and inclusion in the [task library](https://tasks.mechanic.dev/)!
