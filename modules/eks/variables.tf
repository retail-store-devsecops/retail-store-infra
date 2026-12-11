variable "cluster_name" {
  description = "Name of the Amazon EKS cluster"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes control plane version (standard support in eu-west-1)"
  type        = string
  default     = "1.36"
}

variable "vpc_id" {
  description = "ID of the VPC where EKS will be deployed"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for EKS control plane ENIs and worker nodes"
  type        = list(string)
}

variable "endpoint_public_access" {
  description = "Enable public access to the IAM-authenticated EKS API server (for kubectl & GitHub Actions)"
  type        = bool
  default     = true
}

variable "endpoint_public_access_cidrs" {
  description = "CIDR blocks allowed to reach the public EKS API endpoint"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "node_instance_types" {
  description = "Free-Tier eligible ON_DEMAND EC2 instance types for EKS worker nodes"
  type        = list(string)
  default     = ["m7i-flex.large"]
}

variable "node_min_size" {
  description = "Minimum number of worker nodes in the managed node group"
  type        = number
  default     = 1
}

variable "node_desired_size" {
  description = "Desired number of worker nodes in the managed node group"
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Maximum number of worker nodes in the managed node group"
  type        = number
  default     = 3
}

variable "node_disk_size" {
  description = "Root EBS gp3 volume size (GiB) for each worker node"
  type        = number
  default     = 20
}

variable "tags" {
  description = "Common tags applied to all EKS resources"
  type        = map(string)
  default     = {}
}

