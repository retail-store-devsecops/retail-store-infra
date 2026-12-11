variable "project_name" {
  description = "Project base name"
  type        = string
  default     = "retail-store"
}

variable "environment" {
  description = "Deployment environment name"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region (eu-west-1 Ireland)"
  type        = string
  default     = "eu-west-1"
}

variable "azs" {
  description = "2 Availability Zones in eu-west-1"
  type        = list(string)
  default     = ["eu-west-1a", "eu-west-1b"]
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version (Standard Support)"
  type        = string
  default     = "1.36"
}

variable "node_instance_types" {
  description = "Free-Tier eligible ON_DEMAND EC2 instance types for EKS worker nodes"
  type        = list(string)
  default     = ["m7i-flex.large"]
}

variable "node_min_size" {
  description = "Minimum EKS worker nodes"
  type        = number
  default     = 1
}

variable "node_desired_size" {
  description = "Desired EKS worker nodes"
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Maximum EKS worker nodes"
  type        = number
  default     = 3
}

variable "rds_instance_class" {
  description = "Free-Tier eligible Single-AZ RDS instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "enable_catalog_rds" {
  description = "Provision Amazon RDS MySQL 8.0 for the Catalog service"
  type        = bool
  default     = true
}

variable "enable_orders_rds" {
  description = "Provision Amazon RDS PostgreSQL 16 for the Orders service"
  type        = bool
  default     = true
}

variable "github_org" {
  description = "GitHub Organization owning the DevSecOps repositories"
  type        = string
  default     = "retail-store-devsecops"
}

variable "create_oidc_provider" {
  description = "Create the GitHub Actions IAM OIDC provider in this AWS account"
  type        = bool
  default     = true
}

