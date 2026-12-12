resource "aws_security_group" "rds" {
  name        = "${var.identifier}-rds-sg"
  description = "Restrict ${var.identifier} (${var.engine}) access strictly to EKS worker nodes"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.identifier}-rds-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "from_eks_nodes" {
  count = length(var.allowed_security_group_ids)

  security_group_id            = aws_security_group.rds.id
  description                  = "Allow ${var.engine} TCP ${var.port} from EKS worker node SG"
  referenced_security_group_id = var.allowed_security_group_ids[count.index]
  from_port                    = var.port
  to_port                      = var.port
  ip_protocol                  = "tcp"
}

module "rds" {
  source  = "terraform-aws-modules/rds/aws"
  version = "~> 7.0"

  identifier = var.identifier

  engine               = var.engine
  engine_version       = var.engine_version
  family               = var.family
  major_engine_version = var.major_engine_version
  instance_class       = var.instance_class

  # Free-Tier Single-AZ encrypted gp3 storage (disable autoscaling so storage never silently exceeds Free Tier)
  multi_az              = false
  allocated_storage     = var.allocated_storage
  max_allocated_storage = 0
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.username
  port     = var.port

  # Security hardening: AWS Secrets Manager manages & rotates master password (zero plaintext secrets in state)
  manage_master_user_password         = true
  iam_database_authentication_enabled = true

  # Network isolation: placed inside isolated DB subnets with zero public accessibility
  create_db_subnet_group = false
  db_subnet_group_name   = var.db_subnet_group_name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false

  # Maintenance, backups & clean dev teardown
  auto_minor_version_upgrade = true
  backup_retention_period    = 1
  skip_final_snapshot        = true
  deletion_protection        = var.deletion_protection

  tags = var.tags
}

