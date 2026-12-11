variable "aws_region" {
  description = "AWS region for the Terraform remote state S3 bucket"
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Project prefix used for naming resources"
  type        = string
  default     = "retail-store-devsecops"
}

