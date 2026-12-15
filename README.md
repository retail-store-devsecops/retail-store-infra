# Retail Store Infrastructure (`retail-store-infra`)

Terraform Infrastructure-as-Code (IaC) repository provisioning the AWS foundation for the **[Retail Store DevSecOps](https://github.com/retail-store-devsecops)** platform in `eu-west-1` (Ireland), tuned for AWS Free-Tier efficiency and strong network isolation.

![Terraform](https://img.shields.io/badge/Terraform-%E2%89%A51.10-7B42BC?style=flat-square&logo=terraform&logoColor=white)
![AWS Provider](https://img.shields.io/badge/AWS_Provider-~%3E6.0-FF9900?style=flat-square&logo=amazonaws&logoColor=white)
![EKS](https://img.shields.io/badge/Amazon_EKS-1.36-FF9900?style=flat-square&logo=amazoneks&logoColor=white)
![RDS](https://img.shields.io/badge/Amazon_RDS-MySQL_8.0_%7C_PG_16-527FFF?style=flat-square&logo=amazonrds&logoColor=white)
![Trivy](https://img.shields.io/badge/Trivy-IaC_Gate-1904DA?style=flat-square&logo=aquasecurity&logoColor=white)
![OIDC](https://img.shields.io/badge/Auth-Keyless_OIDC_%26_IRSA-DD344C?style=flat-square&logo=amazonaws&logoColor=white)

Part of the three-repository DevSecOps platform:
1. **[`retail-store-sample-app`](https://github.com/retail-store-devsecops/retail-store-sample-app)** — Microservices source code, Dockerfiles, and CI pipelines.
2. **[`retail-store-infra`](https://github.com/retail-store-devsecops/retail-store-infra)** *(this repo)* — Wrapped Terraform modules, S3 remote state bootstrap, and Trivy IaC security checks.
3. **[`retail-store-gitops`](https://github.com/retail-store-devsecops/retail-store-gitops)** — Helm charts, ArgoCD App-of-Apps, External Secrets Operator, Tailscale zero-trust ingress, and Prometheus/Grafana.

---

## AWS Infrastructure Architecture

<p align="center">
  <img src="https://raw.githubusercontent.com/retail-store-devsecops/.github/main/assets/aws-eks-architecture.png" alt="Retail Store DevSecOps AWS EKS and VPC Infrastructure Architecture" width="100%" />
</p>

---

## Repository Structure

```text
.
├── .github/workflows/
│   └── terraform.yml          # fmt, validate, Trivy IaC SARIF + gate, OIDC terraform plan
├── .trivyignore.yaml          # 4 documented Free-Tier / architecture IaC exceptions
├── bootstrap/                 # One-time remote S3 state bucket (versioned, AES256, TLS-only)
├── environments/dev/          # Dev composition (backend.tf, main.tf, variables.tf, outputs.tf, tfvars)
└── modules/
    ├── vpc/                   # 3-tier VPC (2 AZs, 1 shared NAT Gateway, isolated DB subnets)
    ├── eks/                   # EKS 1.36 private node group, add-ons & 3 IRSA roles
    ├── rds/                   # Reusable RDS module (MySQL 8.0 & PostgreSQL 16, SG-chained)
    ├── ecr/                   # 5 private immutable ECR repos with scan-on-push & lifecycle
    └── iam-github-oidc/       # GitHub Actions OIDC provider & CI IAM roles
```

---

## Wrapped Terraform Modules & Defaults (`environments/dev/terraform.tfvars`)

| Module | Key Configuration | Security & Cost Decisions |
| :--- | :--- | :--- |
| **`modules/vpc`** | `10.0.0.0/16` across `eu-west-1a`, `eu-west-1b`<br>• Public: `10.0.1.0/24`, `10.0.2.0/24`<br>• Private: `10.0.11.0/24`, `10.0.12.0/24`<br>• Database: `10.0.21.0/24`, `10.0.22.0/24` | `single_nat_gateway = true` (saves a second NAT Gateway), `create_database_nat_gateway_route = false` (zero internet route for RDS), ELB discovery tags on public/private subnets, no auto-assigned public IPs. |
| **`modules/eks`** | `retail-store-dev-eks`, Kubernetes `1.36`, `ON_DEMAND` `m7i-flex.large` (`min 1`, `desired 2`, `max 3`) | Nodes run in private subnets only, encrypted `gp3` root disks, IMDSv2 hop limit `2`. Add-ons: `coredns`, `kube-proxy`, `vpc-cni`, `eks-pod-identity-agent`, `aws-ebs-csi-driver`. Exports **3 IRSA roles**: `ebs-csi-irsa`, `aws-lb-controller-irsa`, `external-secrets-irsa`. |
| **`modules/rds`** | `catalog`: MySQL `8.0` (`:3306`)<br>`orders`: PostgreSQL `16` (`:5432`)<br>`db.t4g.micro`, `20 GiB gp3`, `multi_az = false` | `publicly_accessible = false`, `storage_encrypted = true`, `max_allocated_storage = 0`, `manage_master_user_password = true` (AWS Secrets Manager), `iam_database_authentication_enabled = true`. SG ingress allows TCP `3306`/`5432` **only** from `module.eks.node_security_group_id`. |
| **`modules/ecr`** | 5 private repositories (`ui`, `catalog`, `cart`, `checkout`, `orders`) | `IMMUTABLE` tags, `scan_on_push = true`, `AES256` encryption, lifecycle policy retaining only recent images. |
| **`modules/iam-github-oidc`** | GitHub OIDC provider (`token.actions.githubusercontent.com`) + 2 IAM roles | `retail-store-dev-github-app-ecr-role` scoped strictly to the 5 ECR repo ARNs. `retail-store-dev-github-infra-tf-role` scoped via OIDC trust policy to `retail-store-infra` *(currently attaches `AdministratorAccess` for Terraform provisioning; narrowing this is a planned hardening step)*. |

---

## Remote State & Native Locking (`bootstrap/`)

- **S3 bucket (`bootstrap/main.tf`):** Versioning enabled, SSE-S3 (`AES256` with `bucket_key_enabled = true`), all public access blocked, and a bucket policy denying non-TLS (`aws:SecureTransport = false`) requests.
- **Native lockfile (`environments/dev/backend.tf`):** Uses Terraform 1.10+ **`use_lockfile = true`** for S3 state locking—no DynamoDB table required.

---

## Provisioning & Clean Teardown

### Prerequisites
- Terraform `>= 1.10.0`
- AWS CLI v2 configured for your target account in `eu-west-1`

### Deploy

```bash
# 1. One-time remote S3 state bucket bootstrap
cd bootstrap
terraform init
terraform apply

# 2. Update environments/dev/backend.tf with your bucket name, then deploy dev
cd ../environments/dev
terraform init
terraform plan
terraform apply

# 3. Configure kubectl
$(terraform output -raw eks_configure_kubectl)
```

> **Note:** Remember to replace the bucket name in `environments/dev/backend.tf` if deploying into a different AWS account.

### Teardown (Avoid Lingering AWS Costs)

Always remove Kubernetes-managed Load Balancers and PVCs **before** running `terraform destroy`, otherwise AWS ENIs/Security Groups can block VPC deletion:

```bash
# 1. Delete ArgoCD root app, Ingresses (ALB + Tailscale), and PVCs
kubectl delete application retail-store-root -n argocd --cascade=foreground
kubectl delete ingress --all -A
kubectl delete pvc --all -n monitoring

# 2. Destroy Terraform-managed AWS resources (104 resources in dev)
cd environments/dev
terraform destroy
```

---

## Terraform Outputs (`environments/dev/outputs.tf`)

| Output | Purpose |
| :--- | :--- |
| `vpc_id` | Provisioned VPC identifier |
| `eks_cluster_name`, `eks_cluster_endpoint`, `eks_configure_kubectl` | Cluster coordinates & ready-to-run `aws eks update-kubeconfig` command |
| `catalog_rds_endpoint`, `catalog_rds_secret_arn` | MySQL `8.0` host:port & AWS Secrets Manager ARN |
| `orders_rds_endpoint`, `orders_rds_secret_arn` | PostgreSQL `16` host:port & AWS Secrets Manager ARN |
| `ecr_repository_urls` | Map of the 5 private ECR repository URLs |
| `github_app_ci_role_arn`, `github_infra_ci_role_arn` | OIDC role ARNs for GitHub Actions variables |
| `aws_lb_controller_role_arn`, `external_secrets_role_arn` | IRSA role ARNs referenced by `retail-store-gitops` |

---

## CI/CD & Trivy IaC Gate (`.github/workflows/terraform.yml`)

Triggered on `push`/`pull_request` to `main` and `workflow_dispatch` (all actions pinned to 40-char commit SHAs, Terraform `1.16.6`):

1. **`validate-and-scan`:** Runs `terraform fmt -check -recursive`, `terraform validate` (in both `bootstrap` and `environments/dev`), **Trivy IaC** `config` scan uploading SARIF to GitHub Code Scanning, and a **blocking gate** (`exit-code: "1"`) on `HIGH`/`CRITICAL` misconfigurations.
2. **`plan`:** Runs `terraform init` and `terraform plan -no-color -input=false` via keyless AWS OIDC whenever repository variable `AWS_TERRAFORM_ROLE_ARN` is configured.

### Documented Exceptions ([`.trivyignore.yaml`](.trivyignore.yaml))
| ID | Justification |
| :--- | :--- |
| `AVD-AWS-0132` | State bucket uses SSE-S3 (`AES256`) + TLS-only + Public Access Block instead of a paid KMS CMK (`$1/key/mo`). |
| `AVD-AWS-0040` | Worker nodes and RDS live in private/isolated subnets; IAM-protected EKS API stays reachable without a paid Bastion/VPN. |
| `AVD-AWS-0041` | GitHub-hosted runners connect from dynamic IP ranges using IAM/Access-Entry authentication. |
| `AVD-AWS-0104` | Private worker nodes need outbound NAT egress to pull container images, Helm charts, and Git repos. |

## Related Repositories

- **[`retail-store-sample-app`](https://github.com/retail-store-devsecops/retail-store-sample-app)** — Microservices source code & CI pipelines
- **[`retail-store-gitops`](https://github.com/retail-store-devsecops/retail-store-gitops)** — ArgoCD GitOps manifests, Helm charts, External Secrets, Tailscale & Prometheus/Grafana
