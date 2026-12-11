output "repository_urls" {
  description = "Map of service name to ECR repository URL"
  value       = { for k, v in module.ecr : k => v.repository_url }
}

output "repository_arns" {
  description = "List of ECR repository ARNs (used for scoping least-privilege IAM roles)"
  value       = [for v in module.ecr : v.repository_arn]
}

