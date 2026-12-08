# Basic example: a single EC2-trusted role with one AWS-managed policy attached.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

module "example" {
  source = "../.."

  roles = {
    ec2-readonly = {
      assume_role_principals = [
        {
          type        = "Service"
          identifiers = ["ec2.amazonaws.com"]
        }
      ]

      managed_policy_arns = [
        "arn:aws:iam::aws:policy/ReadOnlyAccess"
      ]
    }
  }

  tags = {
    ManagedBy = "terraform"
  }
}
