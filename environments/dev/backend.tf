terraform {
  required_version = ">= 1.10.0"

  backend "s3" {
    bucket       = "retail-store-devsecops-tfstate-240797212774-eu-west-1"
    key          = "environments/dev/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

