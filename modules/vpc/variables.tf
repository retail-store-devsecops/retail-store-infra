variable "name" {
  description = "Name prefix for the VPC and networking resources"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "List of 2 Availability Zones in the target region"
  type        = list(string)
  default     = ["eu-west-1a", "eu-west-1b"]

  validation {
    condition     = length(var.azs) == 2
    error_message = "Exactly 2 Availability Zones must be specified for EKS and RDS subnet groups."
  }
}

variable "public_subnets" {
  description = "Public subnet CIDRs (one per AZ, for ELB and single NAT Gateway)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnets" {
  description = "Private subnet CIDRs (one per AZ, for EKS worker nodes and pods)"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "database_subnets" {
  description = "Isolated database subnet CIDRs (one per AZ, no internet/NAT route, for Amazon RDS)"
  type        = list(string)
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "cluster_name" {
  description = "EKS cluster name used for Kubernetes ELB subnet discovery tags"
  type        = string
}

variable "tags" {
  description = "Common tags applied to all VPC resources"
  type        = map(string)
  default     = {}
}

