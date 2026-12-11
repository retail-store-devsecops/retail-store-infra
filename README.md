# Retail Store Infrastructure (`retail-store-infra`)

Terraform Infrastructure-as-Code (IaC) repository for the **Retail Store DevSecOps** platform on AWS.

## Directory Structure

```text
.
├── .github/workflows/      # IaC CI/CD (terraform fmt/validate, Trivy IaC scan, plan & apply)
├── bootstrap/              # Terraform remote state backend (S3 + state locking)
├── modules/                # Reusable Terraform modules
│   ├── vpc/                # Networking, subnets, NAT
│   ├── eks/                # Amazon EKS cluster, node groups, add-ons
│   ├── ecr/                # Private container registries for the 5 microservices
│   └── iam-github-oidc/    # Keyless OIDC IAM roles for GitHub Actions
└── environments/
    └── dev/                # Environment root configuration
```

## Related Repositories

- **[`retail-store-sample-app`](https://github.com/retail-store-devsecops/retail-store-sample-app)** — Application monorepo & CI pipelines
- **[`retail-store-gitops`](https://github.com/retail-store-devsecops/retail-store-gitops)** — ArgoCD GitOps manifests, Helm charts, Prometheus & Grafana
