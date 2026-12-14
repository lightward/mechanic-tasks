# Email your team a customer account request

Tags: Customers, Email

Email your team a signed-in customer’s contact details and form answers for review. This works with the Ask a question or Request a business account starters, or your own Customer accounts form.

* View in the task library: [tasks.mechanic.dev/email-your-team-a-customer-account-request](https://tasks.mechanic.dev/email-your-team-a-customer-account-request)
* Task JSON, for direct import: [task.json](../../tasks/email-your-team-a-customer-account-request.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "event_topic__required": "user/customer_account/request",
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

Email your team a signed-in customer’s contact details and form answers for review. This works with the Ask a question or Request a business account starters, or your own Customer accounts form.

1. In Forms, choose Customer accounts and a starter. Customize the questions.
2. Add this task, choose your team’s recipient inboxes, and copy the form’s **Event topic** from Submission settings into this task’s **Event topic** option. The default is `user/customer_account/request`; other starters have their own topics.
3. Enable the task and approve requested Shopify and email access. Publish the form, then follow its Placement instructions to add it in Shopify’s checkout and accounts editor.
4. Submit as a test customer. Check the event, task run, and team inbox.

The task sends one notification to your team. Reply in your inbox to email the customer at the address on their Shopify profile. If Shopify has no email for them, the notification says so and replies go to the shop’s contact address. Replies never appear on the account or order page. It does not approve accounts, change orders, issue refunds, or promise a response time. Customize the task to connect your own support system, CRM, or other API. Form confirmation means the request was received; tasks run in the background.

Every enabled task subscribed to the topic can run. Use a separate copy of this task and a different topic for a separate workflow, or share one topic when the same tasks should handle several forms. Installing the task does not create a form. Re-running an event may send another email.

Mechanic verifies customer and form visibility at submission. Any task that takes a business action should check current eligibility before making changes. Customer and order access follow Shopify’s normal permissions.

See [Customer account and Order status forms](https://learn.mechanic.dev/core/forms-overview/account-and-order-forms) for setup and visibility.


## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/email-your-team-a-customer-account-request), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/email-your-team-a-customer-account-request.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Request a library task](https://mechanic.dev/feedback/?type=task-request) with an example of what should start the task and what it should do.
