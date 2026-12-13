terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

# ---------------------------------------------------------------------------
# 1. IAM: allow calling ONLY the Nova Lite model (least privilege)
# ---------------------------------------------------------------------------
data "aws_iam_policy_document" "bedrock_invoke" {
  statement {
    sid = "InvokeNovaLite"
    actions = [
      "bedrock:InvokeModel",                   # used by converse()
      "bedrock:InvokeModelWithResponseStream", # used by converse_stream()
    ]
    resources = [
      # Direct model ID: amazon.nova-lite-v1:0
      "arn:aws:bedrock:*::foundation-model/${var.model_id}",
      # Cross-region ID: apac.amazon.nova-lite-v1:0
      # (the profile can route the call to any APAC region, hence the "*" above)
      "arn:aws:bedrock:${var.aws_region}:${data.aws_caller_identity.current.account_id}:inference-profile/${var.inference_profile_prefix}.${var.model_id}",
    ]
  }
}

resource "aws_iam_policy" "bedrock_invoke" {
  name        = "${var.project}-bedrock-invoke"
  description = "Lets the ${var.project} app call ${var.model_id} on Amazon Bedrock"
  policy      = data.aws_iam_policy_document.bedrock_invoke.json
}

# Attach to your IAM user (skipped if iam_user_name is empty,
# e.g. when you sign in as an admin who already has access)
resource "aws_iam_user_policy_attachment" "bedrock_invoke" {
  count      = var.iam_user_name == "" ? 0 : 1
  user       = var.iam_user_name
  policy_arn = aws_iam_policy.bedrock_invoke.arn
}

# ---------------------------------------------------------------------------
# 2. Budget: email you before spending gets out of hand
# ---------------------------------------------------------------------------
resource "aws_budgets_budget" "monthly" {
  name         = "${var.project}-monthly"
  budget_type  = "COST"
  limit_amount = var.monthly_budget_usd
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  # Warn at 80% of actual spend
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.alert_email]
  }

  # Warn early if AWS forecasts you'll go over the limit
  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.alert_email]
  }
}
