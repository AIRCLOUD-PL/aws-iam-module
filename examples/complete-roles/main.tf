# Complete example: multiple roles covering cross-account trust, a custom
# managed policy built from inline_policy_json, and a permissions boundary.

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
    # Trusted by another AWS account (cross-account access).
    cross-account-auditor = {
      assume_role_principals = [
        {
          type        = "AWS"
          identifiers = ["arn:aws:iam::123456789012:root"]
        }
      ]

      managed_policy_arns = [
        "arn:aws:iam::aws:policy/SecurityAudit"
      ]
    }

    # Custom inline policy document turned into a managed policy.
    app-secrets-reader = {
      assume_role_principals = [
        {
          type        = "Service"
          identifiers = ["lambda.amazonaws.com"]
        }
      ]

      inline_policy_json = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Effect = "Allow"
            Action = [
              "secretsmanager:GetSecretValue",
              "secretsmanager:DescribeSecret"
            ]
            Resource = "arn:aws:secretsmanager:eu-west-1:123456789012:secret:app/*"
          }
        ]
      })
    }

    # Role with a permissions boundary set.
    scoped-deployer = {
      assume_role_principals = [
        {
          type        = "Service"
          identifiers = ["codebuild.amazonaws.com"]
        }
      ]

      managed_policy_arns = [
        "arn:aws:iam::aws:policy/PowerUserAccess"
      ]

      permissions_boundary_arn = "arn:aws:iam::123456789012:policy/DeveloperBoundary"
      max_session_duration     = 7200
    }
  }

  tags = {
    ManagedBy = "terraform"
    Example   = "complete-roles"
  }
}
