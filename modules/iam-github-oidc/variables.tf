variable "name_prefix" {
  description = "Prefix for IAM role and policy names"
  type        = string
}

variable "github_org" {
  description = "GitHub Organization name"
  type        = string
  default     = "retail-store-devsecops"
}

variable "app_repo_name" {
  description = "Application monorepo name (allowed to push images to ECR)"
  type        = string
  default     = "retail-store-sample-app"
}

variable "infra_repo_name" {
  description = "Infrastructure repository name (allowed to run Terraform CI/CD)"
  type        = string
  default     = "retail-store-infra"
}

variable "ecr_repository_arns" {
  description = "List of ECR repository ARNs that the App CI role is permitted to push to"
  type        = list(string)
}

variable "create_oidc_provider" {
  description = "Create the GitHub Actions IAM OIDC provider (set false if one already exists in the AWS account)"
  type        = bool
  default     = true
}

variable "existing_oidc_provider_arn" {
  description = "ARN of an existing GitHub Actions IAM OIDC provider (used when create_oidc_provider = false)"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common tags applied to IAM resources"
  type        = map(string)
  default     = {}
}

