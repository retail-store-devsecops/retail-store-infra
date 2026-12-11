# Retail Store Infrastructure (`retail-store-infra`)

Terraform Infrastructure-as-Code (IaC) repository for the **Retail Store DevSecOps** platform on AWS (`eu-west-1` Ireland).

## Architecture Highlights

- **Region & AZs:** `eu-west-1` (`eu-west-1a`, `eu-west-1b`)
- **3-Tier Networking (`modules/vpc`):**
  - **Public Subnets** (`10.0.1.0/24`, `10.0.2.0/24`) — Internet-facing Load Balancer & **1 Single NAT Gateway** (cost-optimized)
  - **Private Subnets** (`10.0.11.0/24`, `10.0.12.0/24`) — **Amazon EKS** `ON_DEMAND` worker nodes (`m7i-flex.large`, Free-Tier eligible)
  - **Isolated Database Subnets** (`10.0.21.0/24`, `10.0.22.0/24`) — **Amazon RDS** (`db.t4g.micro` Single-AZ MySQL 8.0 for `catalog` & PostgreSQL 16 for `orders`, zero internet/NAT route)
- **Container Registry (`modules/ecr`):** 5 private `IMMUTABLE` ECR repositories (`ui`, `catalog`, `cart`, `checkout`, `orders`) with scan-on-push & lifecycle retention
- **Keyless CI/CD (`modules/iam-github-oidc`):** GitHub Actions IAM OIDC provider & least-privilege roles
- **Remote State (`bootstrap/`):** Encrypted, versioned S3 bucket with Terraform native state locking (`use_lockfile = true`)
- **IaC Security (`.github/workflows/terraform.yml`):** Automated `terraform fmt`, `terraform validate`, and **Trivy IaC** security gate

## Provisioning Usage

```bash
# 1. Bootstrap remote S3 state bucket (one-time)
cd bootstrap
terraform init
terraform apply

# 2. Deploy Dev Infrastructure
cd ../environments/dev
terraform init
terraform plan
terraform apply
```

## Related Repositories

- **[`retail-store-sample-app`](https://github.com/retail-store-devsecops/retail-store-sample-app)** — Application monorepo & CI pipelines
- **[`retail-store-gitops`](https://github.com/retail-store-devsecops/retail-store-gitops)** — ArgoCD GitOps manifests, Helm charts, Prometheus & Grafana
