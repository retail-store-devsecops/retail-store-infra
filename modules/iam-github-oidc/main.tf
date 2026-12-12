data "tls_certificate" "github" {
  count = var.create_oidc_provider ? 1 : 0
  url   = "https://token.actions.githubusercontent.com"
}

resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 1 : 0

  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
  thumbprint_list = [
    "6938fd4d98bab03faadb97b34396831e3780aea1",
    "1c58a3a8518e8759bf075b76b750d4f2df264fcd",
    data.tls_certificate.github[0].certificates[0].sha1_fingerprint,
  ]

  tags = var.tags
}

locals {
  oidc_provider_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : var.existing_oidc_provider_arn
}

# 1. Least-Privilege App CI Role (scoped strictly to pushing images to our 5 ECR repositories)
data "aws_iam_policy_document" "app_ci_assume_role" {
  statement {
    sid     = "GitHubActionsAppRepoOIDC"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_org}*/${var.app_repo_name}*:*"]
    }
  }
}

resource "aws_iam_role" "app_ci_ecr" {
  name               = "${var.name_prefix}-github-app-ecr-role"
  assume_role_policy = data.aws_iam_policy_document.app_ci_assume_role.json
  tags               = var.tags
}

data "aws_iam_policy_document" "app_ci_ecr_permissions" {
  statement {
    sid       = "ECRAuthToken"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "ECRPushPullScopedRepos"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:CompleteLayerUpload",
      "ecr:DescribeImages",
      "ecr:DescribeRepositories",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
    ]
    resources = var.ecr_repository_arns
  }
}

resource "aws_iam_role_policy" "app_ci_ecr" {
  name   = "${var.name_prefix}-ecr-push-policy"
  role   = aws_iam_role.app_ci_ecr.id
  policy = data.aws_iam_policy_document.app_ci_ecr_permissions.json
}

# 2. Infra CI Role (scoped to retail-store-infra for Terraform plan on PR & apply on main)
data "aws_iam_policy_document" "infra_ci_assume_role" {
  statement {
    sid     = "GitHubActionsInfraRepoOIDC"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_org}*/${var.infra_repo_name}*:*"]
    }
  }
}

resource "aws_iam_role" "infra_ci_terraform" {
  name               = "${var.name_prefix}-github-infra-tf-role"
  assume_role_policy = data.aws_iam_policy_document.infra_ci_assume_role.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "infra_ci_admin" {
  role       = aws_iam_role.infra_ci_terraform.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

