output "cluster_name" {
  description = "Name of the EKS cluster"
  value       = module.eks.cluster_name
}

output "cluster_arn" {
  description = "ARN of the EKS cluster"
  value       = module.eks.cluster_arn
}

output "cluster_endpoint" {
  description = "Endpoint URL for the EKS Kubernetes API server"
  value       = module.eks.cluster_endpoint
}

output "cluster_version" {
  description = "Kubernetes server version of the EKS cluster"
  value       = module.eks.cluster_version
}

output "cluster_certificate_authority_data" {
  description = "Base64-encoded certificate authority data for the EKS cluster"
  value       = module.eks.cluster_certificate_authority_data
}

output "oidc_provider" {
  description = "OIDC issuer URL without https:// (used in IRSA trust policies)"
  value       = module.eks.oidc_provider
}

output "oidc_provider_arn" {
  description = "IAM OIDC provider ARN for the EKS cluster"
  value       = module.eks.oidc_provider_arn
}

output "node_security_group_id" {
  description = "Security Group ID attached to EKS worker nodes (used to authorize RDS access)"
  value       = module.eks.node_security_group_id
}

output "cluster_security_group_id" {
  description = "Primary Security Group ID of the EKS cluster"
  value       = module.eks.cluster_security_group_id
}

output "aws_lb_controller_role_arn" {
  description = "IRSA IAM Role ARN for the AWS Load Balancer Controller"
  value       = module.aws_lb_controller_irsa.arn
}

output "external_secrets_role_arn" {
  description = "IRSA IAM Role ARN for External Secrets Operator"
  value       = module.external_secrets_irsa.arn
}

