output "bedrock_policy_arn" {
  description = "Attach this policy to any user/role that runs the app"
  value       = aws_iam_policy.bedrock_invoke.arn
}

output "model_ids_for_env" {
  description = "Values you can put in BEDROCK_MODEL_ID in .env"
  value = {
    direct       = var.model_id
    cross_region = "${var.inference_profile_prefix}.${var.model_id}"
  }
}
