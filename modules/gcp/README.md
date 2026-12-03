# Google Cloud budget

A billing budget scoped to project numbers or the whole billing account, email notification channels, and CURRENT_SPEND and FORECASTED_SPEND threshold rules.

```hcl
module "budget" {
  source = "github.com/oreondev/terraform-cloud-budgets//modules/gcp?ref=v0.1.1"
  # inputs: see variables.tf, every input has a description
}
```

A complete root module is in [`examples/gcp`](../../examples/gcp). Notes and caveats are in the [repository README](../../README.md).
