variable "identifier" {
  description = "Unique identifier for the RDS database instance"
  type        = string
}

variable "engine" {
  description = "Database engine (mysql or postgres)"
  type        = string

  validation {
    condition     = contains(["mysql", "postgres"], var.engine)
    error_message = "Engine must be either 'mysql' or 'postgres'."
  }
}

variable "engine_version" {
  description = "Database engine version (e.g., '8.0' for MySQL or '16' for PostgreSQL)"
  type        = string
}

variable "family" {
  description = "DB parameter group family (e.g., 'mysql8.0' or 'postgres16')"
  type        = string
}

variable "major_engine_version" {
  description = "DB option group major engine version (e.g., '8.0' or '16')"
  type        = string
}

variable "instance_class" {
  description = "Free-Tier eligible RDS instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Allocated storage in GiB (20 GiB minimum for Free-Tier SSD)"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Initial database name created inside the RDS instance"
  type        = string
}

variable "username" {
  description = "Master database username"
  type        = string
}

variable "port" {
  description = "Database TCP port (3306 for MySQL, 5432 for PostgreSQL)"
  type        = number
}

variable "vpc_id" {
  description = "ID of the VPC where the RDS Security Group will be created"
  type        = string
}

variable "db_subnet_group_name" {
  description = "Name of the isolated RDS DB Subnet Group created by the VPC module"
  type        = string
}

variable "allowed_security_group_ids" {
  description = "List of Security Group IDs allowed to connect to this RDS instance (EKS Node SG)"
  type        = list(string)
}

variable "deletion_protection" {
  description = "Enable RDS deletion protection (false in dev to allow clean terraform destroy)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags applied to RDS and Security Group resources"
  type        = map(string)
  default     = {}
}

