# Email your team a POS customer follow-up request

Tags: Customers, Email

Send your team a customer’s contact details and optional short answers when staff request a follow-up from Shopify POS. No sale is required.

* View in the task library: [tasks.mechanic.dev/email-your-team-a-pos-customer-follow-up-request](https://tasks.mechanic.dev/email-your-team-a-pos-customer-follow-up-request)
* Task JSON, for direct import: [task.json](../../tasks/email-your-team-a-pos-customer-follow-up-request.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "pos_event_topic__required": "user/pos/customer_follow_up",
  "email_recipients__email_array_required": []
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
{{ options.pos_event_topic__required }}
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Send your team a customer’s contact details and optional short answers when staff request a follow-up from Shopify POS. No sale is required.

1. Add this task, choose the recipient inboxes, and enable it. Approve any requested Shopify customer access and email access.
2. In Forms, choose Point of Sale → Request a customer follow-up.
3. In Submission settings, use Run tasks now. Set the form’s Event topic and this task’s POS event topic option to the same value. Both default to `user/pos/customer_follow_up`.
4. Save and publish the form. In Shopify admin, open **Point of Sale → Edit Point of Sale → Apps**, select the Mechanic extension, enable **Activate on: Customer details**, and save. This one-time activation applies across locations and is separate from adding the home tile.
5. In Shopify POS, open a customer → Mechanic actions → Request a customer follow-up, optionally add a short note, and submit.
6. Check the event and team inbox. Receipt confirmation means the event was accepted; task execution and email delivery happen in the background.

The customer action appears in POS only while its topic has at least one enabled task subscriber. Cart-saving forms are unaffected.

This uses ordinary Mechanic subscriptions: every enabled task subscribed to the topic can run. Use different topics for separate workflows, or share a topic when the same tasks should receive several forms. The form ID is available in `event.data.pos.form_id` if your custom task needs to distinguish forms.

The event includes the viewed customer in `event.data.customer` and short answers in `event.data.answers`. This task reads the customer’s current name, email, and phone from Shopify and emails your configured team, not the customer. It does not update marketing consent or send marketing email. Other tasks can use the same event to call a CRM, service system, ERP, or another API.

Requires the POS customer-action API, UI, extension, and shop rollout flag. Installing this task does not enable POS or create a form. Re-running an accepted event can send another email.
See the [POS Forms guide](https://learn.mechanic.dev/core/forms/pos-forms) for placement, prefill, and troubleshooting.


## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/email-your-team-a-pos-customer-follow-up-request), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/email-your-team-a-pos-customer-follow-up-request.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Submit your [task requests](https://mechanic.canny.io/task-requests) for consideration by the Mechanic community, and they may be chosen for development and inclusion in the [task library](https://tasks.mechanic.dev/)!
