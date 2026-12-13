variable "project" {
  description = "Prefix for resource names"
  type        = string
  default     = "bedrock-learning"
}

variable "aws_region" {
  description = "Region the app calls Bedrock in (must match AWS_REGION in .env)"
  type        = string
  default     = "ap-southeast-1"
}

variable "model_id" {
  description = "Bedrock model the app is allowed to call (BEDROCK_MODEL_ID without the apac. prefix)"
  type        = string
  default     = "amazon.nova-lite-v1:0"
}

variable "inference_profile_prefix" {
  description = "Cross-region inference prefix for this region (apac, us, eu)"
  type        = string
  default     = "apac"
}

variable "iam_user_name" {
  description = "IAM user to attach the Bedrock policy to. Leave empty to only create the policy."
  type        = string
  default     = ""
}

variable "monthly_budget_usd" {
  description = "Monthly spend limit for the budget alert"
  type        = string
  default     = "5"
}

variable "alert_email" {
  description = "Email that receives budget alerts"
  type        = string
}
