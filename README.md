# terraform-cloud-budgets

Budgets with alerts for **AWS, Azure and Google Cloud** from one repository, with the same inputs on each: a monthly limit, a list of emails, and the percentages at which to alert on actual and forecasted spend.

Nobody plans to overspend; bills grow because nobody is told in time. A budget alert at 50%, 80% and 100% of the expected month, plus one on the forecast, is the cheapest cost control there is, and most accounts we review do not have it.

## Modules

| Module | Creates |
|---|---|
| `modules/aws` | An AWS Budgets cost budget (monthly), an SNS topic that Budgets can publish to, email subscriptions, and ACTUAL + FORECASTED notifications per threshold. Optional cost filters (tag, linked account, service). |
| `modules/azure` | A subscription consumption budget with Actual and Forecasted notifications per threshold; optional Azure Monitor action group for webhooks and SMS. |
| `modules/gcp` | A billing budget scoped to project numbers (or the whole billing account), email notification channels, CURRENT_SPEND and FORECASTED_SPEND threshold rules, optional Pub/Sub topic. |

## Usage

```hcl
module "aws_budget" {
  source        = "github.com/oreondev/terraform-cloud-budgets//modules/aws"
  name          = "platform-prod"
  monthly_limit = 4000
  emails        = ["cloud-bills@example.com"]
  cost_filters  = { LinkedAccount = ["123456789012"] }
}

module "azure_budget" {
  source          = "github.com/oreondev/terraform-cloud-budgets//modules/azure"
  name            = "platform-prod"
  subscription_id = "00000000-0000-0000-0000-000000000000"
  monthly_limit   = 3000
  start_date      = "2026-11-01T00:00:00Z"
  emails          = ["cloud-bills@example.com"]
}

module "gcp_budget" {
  source             = "github.com/oreondev/terraform-cloud-budgets//modules/gcp"
  name               = "platform-prod"
  billing_account    = "012345-6789AB-CDEF01"
  project_numbers    = ["123456789012"]
  monitoring_project = "ops-monitoring"
  monthly_limit      = 2500
  emails             = ["cloud-bills@example.com"]
}
```

Defaults on all three: alert at 50%, 80% and 100% of the limit on actual spend, and at 100% on the forecast. Change `actual_thresholds` and `forecast_thresholds` per module.

See `examples/` for a complete root module per cloud.

## Notes that save an hour

- **AWS** forecast alerts need a few weeks of billing history before they can fire. Email subscribers must confirm the SNS subscription. Budgets are account-wide unless you set `cost_filters`.
- **Azure** budgets must start on the first of a month (`start_date`). Amounts are in the subscription's billing currency.
- **Google Cloud** wants project *numbers*, not IDs (`gcloud projects describe PROJECT_ID --format='value(projectNumber)'`). The Terraform principal needs `roles/billing.costsManager` on the billing account and the Billing Budget API enabled on the project it runs in. `disable_default_iam_recipients` is true by default so that only your channels are emailed.
- An alert is only a control if it reaches a person who can act. Point the emails at people, not a shared inbox nobody reads.

## Validation

`terraform init -backend=false && terraform validate` runs on every module in CI (see `.github/workflows/ci.yml`). `tflint` and `trivy config` run as well; HIGH and CRITICAL findings fail the build, and the one accepted finding (if any) carries a `trivy:ignore` comment with its reason.

## When alerts fire

The budget tells you *that* spend is off; the next question is *where*. Our [one-week AWS cost review](https://www.oreonit.com/who-owns-your-aws-bill-one-week-cost-review/) is the routine we use to answer it, and the [cloud cost optimization review](https://www.oreonit.com/cloud-cost-optimization-review/) is the fixed-price version if you would like it done for you.

## Licence

MIT. Maintained by [Oreon IT](https://www.oreonit.com/).
