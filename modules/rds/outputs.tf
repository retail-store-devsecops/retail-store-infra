output "db_instance_identifier" {
  description = "RDS instance identifier"
  value       = module.rds.db_instance_identifier
}

output "db_instance_address" {
  description = "RDS hostname (without port)"
  value       = module.rds.db_instance_address
}

output "db_instance_endpoint" {
  description = "RDS connection endpoint (host:port)"
  value       = module.rds.db_instance_endpoint
}

output "db_instance_port" {
  description = "RDS database port"
  value       = module.rds.db_instance_port
}

output "db_instance_name" {
  description = "Database name"
  value       = module.rds.db_instance_name
}

output "db_instance_username" {
  description = "Master username"
  value       = module.rds.db_instance_username
}

output "db_master_user_secret_arn" {
  description = "ARN of the AWS Secrets Manager secret holding the RDS master password"
  value       = module.rds.db_instance_master_user_secret_arn
}

output "security_group_id" {
  description = "ID of the dedicated RDS Security Group"
  value       = aws_security_group.rds.id
}

