# Email your team a customer order request

Tags: Email, Orders

Email your team a signed-in customer’s order and contact details and form answers for review. This works with the Ask about an order or Report an order problem starters, or your own Order status form.

* View in the task library: [tasks.mechanic.dev/email-your-team-a-customer-order-request](https://tasks.mechanic.dev/email-your-team-a-customer-order-request)
* Task JSON, for direct import: [task.json](../../tasks/email-your-team-a-customer-order-request.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "event_topic__required": "user/order/request",
  "email_recipients__email_array_required": []
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
{{ options.event_topic__required }}
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Email your team a signed-in customer’s order and contact details and form answers for review. This works with the Ask about an order or Report an order problem starters, or your own Order status form.

1. In Forms, choose Order status and a starter. Customize the questions.
2. Add this task, choose your team’s recipient inboxes, and copy the form’s **Event topic** from Submission settings into this task’s **Event topic** option. The default is `user/order/request`; other starters have their own topics.
3. Enable the task and approve requested Shopify and email access. Publish the form, then follow its Placement instructions to add it in Shopify’s checkout and accounts editor.
4. Submit as a test customer from their own order. Check the event, task run, and team inbox.

The task sends one notification to your team. Reply in your inbox to email the customer at the address on their Shopify profile. If Shopify has no email for them, the notification says so and replies go to the shop’s contact address. Replies never appear on the account or order page. It does not approve accounts, change orders, issue refunds, or promise a response time. Customize the task to connect your own support system, CRM, or other API. Form confirmation means the request was received; tasks run in the background.

Every enabled task subscribed to the topic can run. Use a separate copy of this task and a different topic for a separate workflow, or share one topic when the same tasks should handle several forms. Installing the task does not create a form. Re-running an event may send another email.

Mechanic verifies customer and order ownership and form visibility at submission. This task reads the order again and skips the email if it no longer belongs to that customer. Any task that takes a business action should check current eligibility before making changes. Customer and order access follow Shopify’s normal permissions.

See [Customer account and Order status forms](https://learn.mechanic.dev/core/forms-overview/account-and-order-forms) for setup and visibility.


## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/email-your-team-a-customer-order-request), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/email-your-team-a-customer-order-request.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Request a library task](https://mechanic.dev/feedback/?type=task-request) with an example of what should start the task and what it should do.
