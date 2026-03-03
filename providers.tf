terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend is configured per-region via -backend-config flag.
  # See config/us-east-1/backend.hcl and config/eu-west-1/backend.hcl
  backend "s3" {}
}

# Primary region – hosts Cognito + its own compute stack
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

# Secondary region – compute stack only
provider "aws" {
  alias  = "eu_west_1"
  region = "eu-west-1"
}
