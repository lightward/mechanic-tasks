# Email your team a POS customer follow-up request

Tags: Customers, Email

Send your team a customer’s contact details and optional short answers when staff request a follow-up from Shopify POS. No sale is required.

* View in the task library: [tasks.mechanic.dev/email-your-team-a-pos-customer-follow-up-request](https://tasks.mechanic.dev/email-your-team-a-pos-customer-follow-up-request)
* Task JSON, for direct import: [task.json](../../tasks/email-your-team-a-pos-customer-follow-up-request.json)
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
mechanic/user/customer
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Send your team a customer’s contact details and optional short answers when staff request a follow-up from Shopify POS. No sale is required.

## Set up

1. Add this task, set the recipient inboxes, and enable it. Approve the requested customer access and Mechanic email access.
2. In Mechanic, open Forms → Create form → Point of Sale → Request a customer follow-up.
3. In Submission settings, choose this task. Keep the optional note, remove it for a button with no questions, or add up to three short questions. Save and publish.
4. In Shopify POS, open a customer and choose Mechanic actions. Open Request a customer follow-up and send a test request. Check its event in Mechanic and your team’s inbox.

POS customer actions must be enabled and deployed for the shop. Installing this task does not create a form or enable POS access. The email goes to your configured team, never automatically to the customer. The email uses the customer’s current Shopify details when the task runs; this action does not collect marketing consent.

## Behavior

The button queues an ordinary mechanic/user/customer event for the connected task. The selected customer is available as customer, and optional answers as input. No webhook URL or shared secret is needed. Request received means the request was accepted; task execution and email delivery happen in the background and cannot return a result to POS.

A repeated tap or retry of the same request reuses its receipt. Intentionally sending another request, manually rerunning an event, or retrying an email action may send another email. Check the event before doing so.

You can adapt this task to send the request to your CRM, service system, or another API. Those custom integrations need their own configuration and testing.


## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/email-your-team-a-pos-customer-follow-up-request), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/email-your-team-a-pos-customer-follow-up-request.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Submit your [task requests](https://mechanic.canny.io/task-requests) for consideration by the Mechanic community, and they may be chosen for development and inclusion in the [task library](https://tasks.mechanic.dev/)!
