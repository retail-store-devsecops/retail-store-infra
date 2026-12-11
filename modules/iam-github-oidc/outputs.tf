output "oidc_provider_arn" {
  description = "ARN of the GitHub Actions IAM OIDC provider"
  value       = local.oidc_provider_arn
}

output "app_ci_role_arn" {
  description = "IAM Role ARN for retail-store-sample-app GitHub Actions (ECR push)"
  value       = aws_iam_role.app_ci_ecr.arn
}

output "infra_ci_role_arn" {
  description = "IAM Role ARN for retail-store-infra GitHub Actions (Terraform CI/CD)"
  value       = aws_iam_role.infra_ci_terraform.arn
}

