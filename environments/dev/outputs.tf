output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "eks_cluster_name" {
  description = "EKS Cluster Name"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "EKS API Server Endpoint"
  value       = module.eks.cluster_endpoint
}

output "eks_configure_kubectl" {
  description = "Command to configure local kubeconfig"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}

output "catalog_rds_endpoint" {
  description = "Catalog MySQL RDS endpoint (host:port)"
  value       = var.enable_catalog_rds ? module.catalog_rds[0].db_instance_endpoint : null
}

output "catalog_rds_secret_arn" {
  description = "Secrets Manager ARN containing Catalog RDS master password"
  value       = var.enable_catalog_rds ? module.catalog_rds[0].db_master_user_secret_arn : null
}

output "orders_rds_endpoint" {
  description = "Orders PostgreSQL RDS endpoint (host:port)"
  value       = var.enable_orders_rds ? module.orders_rds[0].db_instance_endpoint : null
}

output "orders_rds_secret_arn" {
  description = "Secrets Manager ARN containing Orders RDS master password"
  value       = var.enable_orders_rds ? module.orders_rds[0].db_master_user_secret_arn : null
}

output "ecr_repository_urls" {
  description = "Map of microservice ECR repository URLs"
  value       = module.ecr.repository_urls
}

output "github_app_ci_role_arn" {
  description = "OIDC IAM Role ARN to configure in retail-store-sample-app GitHub Actions"
  value       = module.github_oidc.app_ci_role_arn
}

output "github_infra_ci_role_arn" {
  description = "OIDC IAM Role ARN to configure in retail-store-infra GitHub Actions"
  value       = module.github_oidc.infra_ci_role_arn
}

output "aws_lb_controller_role_arn" {
  description = "IRSA IAM Role ARN for AWS Load Balancer Controller in kube-system"
  value       = module.eks.aws_lb_controller_role_arn
}

output "external_secrets_role_arn" {
  description = "IRSA IAM Role ARN for External Secrets Operator in external-secrets"
  value       = module.eks.external_secrets_role_arn
}

