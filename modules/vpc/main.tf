module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = var.name
  cidr = var.vpc_cidr
  azs  = var.azs

  public_subnets   = var.public_subnets
  private_subnets  = var.private_subnets
  database_subnets = var.database_subnets

  # Cost-optimized NAT architecture: 1 single NAT Gateway serving both private AZs
  enable_nat_gateway     = true
  single_nat_gateway     = true
  one_nat_gateway_per_az = false

  # DNS support required for EKS & RDS private hostnames
  enable_dns_hostnames = true
  enable_dns_support   = true

  # Security hardening: do not auto-assign public IPs on subnet launch
  map_public_ip_on_launch = false

  # Isolated Database Subnets: dedicated route table with ZERO internet or NAT route
  create_database_subnet_group           = true
  create_database_subnet_route_table     = true
  create_database_internet_gateway_route = false
  create_database_nat_gateway_route      = false

  # Security hardening: lock down the default VPC Security Group (zero ingress/egress)
  manage_default_security_group  = true
  default_security_group_ingress = []
  default_security_group_egress  = []

  # Kubernetes Load Balancer Controller discovery tags
  public_subnet_tags = {
    "kubernetes.io/role/elb"                    = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb"           = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }

  tags = var.tags
}

