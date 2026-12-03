# Azure budget

A subscription consumption budget with Actual and Forecasted notifications per threshold, and an optional Azure Monitor action group.

```hcl
module "budget" {
  source = "github.com/oreondev/terraform-cloud-budgets//modules/azure?ref=v0.1.1"
  # inputs: see variables.tf, every input has a description
}
```

A complete root module is in [`examples/azure`](../../examples/azure). Notes and caveats are in the [repository README](../../README.md).
