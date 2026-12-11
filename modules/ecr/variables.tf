variable "repository_prefix" {
  description = "Prefix for ECR repository names (e.g., retail-store/<service>)"
  type        = string
  default     = "retail-store"
}

variable "services" {
  description = "Set of microservice names to create private ECR repositories for"
  type        = set(string)
  default     = ["ui", "catalog", "cart", "checkout", "orders"]
}

variable "keep_last_images" {
  description = "Number of recent container images to retain per repository"
  type        = number
  default     = 15
}

variable "force_delete" {
  description = "Allow deleting repositories even if they contain images (convenient for dev teardown)"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags applied to ECR repositories"
  type        = map(string)
  default     = {}
}

