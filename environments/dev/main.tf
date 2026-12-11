locals {
  name_prefix  = "${var.project_name}-${var.environment}"
  cluster_name = "${local.name_prefix}-eks"

  common_tags = {
    Project      = var.project_name
    Environment  = var.environment
    ManagedBy    = "Terraform"
    Organization = var.github_org
  }
}

# 1. Networking: 2 AZs, 1 Single NAT Gateway, Public + Private (EKS) + Isolated Database (RDS) Subnets
module "vpc" {
  source = "../../modules/vpc"

  name         = "${local.name_prefix}-vpc"
  vpc_cidr     = var.vpc_cidr
  azs          = var.azs
  cluster_name = local.cluster_name

  public_subnets   = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnets  = ["10.0.11.0/24", "10.0.12.0/24"]
  database_subnets = ["10.0.21.0/24", "10.0.22.0/24"]

  tags = local.common_tags
}

# 2. Private-Subnet EKS Cluster (ON_DEMAND Free-Tier Eligible m7i-flex.large Worker Nodes)
module "eks" {
  source = "../../modules/eks"

  cluster_name       = local.cluster_name
  kubernetes_version = var.kubernetes_version

  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnets

  node_instance_types = var.node_instance_types
  node_min_size       = var.node_min_size
  node_desired_size   = var.node_desired_size
  node_max_size       = var.node_max_size

  tags = local.common_tags
}

# 3. Amazon RDS (Isolated DB Subnets, Single-AZ Free-Tier db.t4g.micro, reachable ONLY from EKS Node SG)
module "catalog_rds" {
  count  = var.enable_catalog_rds ? 1 : 0
  source = "../../modules/rds"

  identifier           = "${local.name_prefix}-catalog-mysql"
  engine               = "mysql"
  engine_version       = "8.0"
  family               = "mysql8.0"
  major_engine_version = "8.0"
  instance_class       = var.rds_instance_class

  db_name  = "catalog"
  username = "catalog_admin"
  port     = 3306

  vpc_id                     = module.vpc.vpc_id
  db_subnet_group_name       = module.vpc.database_subnet_group_name
  allowed_security_group_ids = [module.eks.node_security_group_id]

  tags = merge(local.common_tags, {
    Service = "catalog"
  })
}

module "orders_rds" {
  count  = var.enable_orders_rds ? 1 : 0
  source = "../../modules/rds"

  identifier           = "${local.name_prefix}-orders-postgres"
  engine               = "postgres"
  engine_version       = "16"
  family               = "postgres16"
  major_engine_version = "16"
  instance_class       = var.rds_instance_class

  db_name  = "orders"
  username = "orders_admin"
  port     = 5432

  vpc_id                     = module.vpc.vpc_id
  db_subnet_group_name       = module.vpc.database_subnet_group_name
  allowed_security_group_ids = [module.eks.node_security_group_id]

  tags = merge(local.common_tags, {
    Service = "orders"
  })
}

# 4. Private Immutable ECR Repositories for the 5 Microservices
module "ecr" {
  source = "../../modules/ecr"

  repository_prefix = var.project_name
  services          = ["ui", "catalog", "cart", "checkout", "orders"]

  tags = local.common_tags
}

# 5. Keyless GitHub Actions OIDC Provider & Least-Privilege Roles
module "github_oidc" {
  source = "../../modules/iam-github-oidc"

  name_prefix          = local.name_prefix
  github_org           = var.github_org
  create_oidc_provider = var.create_oidc_provider
  ecr_repository_arns  = module.ecr.repository_arns

  tags = local.common_tags
}

