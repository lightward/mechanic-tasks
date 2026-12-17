# Auto-tag products with their vendors

Tags: Auto-Tag, Products, Vendor

Use this task to copy each product's vendor to the product's tag. Optionally, you can apply a prefix to all vendor tags (e.g. "vendor-"). Run this task manually to scan every product in your store. Otherwise, this task will run for specific products, whenever a product is created or updated.

* View in the task library: [tasks.mechanic.dev/auto-tag-products-with-their-vendors](https://tasks.mechanic.dev/auto-tag-products-with-their-vendors)
* Task JSON, for direct import: [task.json](../../tasks/auto-tag-products-with-their-vendors.json)
* Preview task code: [script.liquid](./script.liquid)

## Default options

```json
{
  "apply_this_prefix_to_vendor_tags": null
}
```

[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)

## Subscriptions

```liquid
shopify/products/create
shopify/products/update
mechanic/user/trigger
```

[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)

## Documentation

Use this task to copy each product's vendor to the product's tag. Optionally, you can apply a prefix to all vendor tags (e.g. "vendor-"). Run this task manually to scan every product in your store. Otherwise, this task will run for specific products, whenever a product is created or updated.

__Note__: When using the vendor tag prefix option, any tags on a product that contain that prefix, but do not match the current vendor, will be removed. This does _not_ happen when the prefix option is not used or has been changed.

## Installing this task

Find this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/auto-tag-products-with-their-vendors), and use the "Try this task" button. Or, import [this task's JSON export](../../tasks/auto-tag-products-with-their-vendors.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.

## Contributions

Found a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).

## Task requests

Have an idea for a reusable task? [Email the Mechanic team](mailto:team@usemechanic.com?subject=Mechanic%20task%20request) with an example of what should start the task and what it should do.
