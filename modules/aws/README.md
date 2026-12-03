# AWS budget

An AWS Budgets monthly cost budget, an SNS topic that Budgets can publish to, email subscriptions, and ACTUAL and FORECASTED notifications per threshold.

```hcl
module "budget" {
  source = "github.com/oreondev/terraform-cloud-budgets//modules/aws?ref=v0.1.1"
  # inputs: see variables.tf, every input has a description
}
```

A complete root module is in [`examples/aws`](../../examples/aws). Notes and caveats are in the [repository README](../../README.md).
