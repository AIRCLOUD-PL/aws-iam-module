# Security Policy

## Supported Versions

We actively support the following versions with security updates:

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

If you discover a security vulnerability in this Terraform module, please report it to our security team.

### How to Report

1. **Do not create a public GitHub issue** for security vulnerabilities
2. Email security@aircloud.pl with details
3. Include:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

### Response Timeline

- **Initial Response**: Within 24 hours
- **Vulnerability Assessment**: Within 72 hours
- **Fix Development**: Within 1-2 weeks for critical issues
- **Public Disclosure**: After fix is deployed

## Security Best Practices

This module implements several security best practices:

- **Least Privilege by Design**: trust policies are built only from the `assume_role_principals` you declare — there is no implicit wildcard principal, and no role can be assumed by anything you did not list.
- **Explicit Boundaries**: `permissions_boundary_arn` is a first-class input on every role, so a permissions boundary is always a deliberate choice rather than an afterthought.
- **Reusable, Auditable Policies**: custom policy documents (`inline_policy_json`) are created as standalone `aws_iam_policy` resources rather than embedded role policies, so they stay visible in IAM Access Analyzer, show their own attachment history, and can be reviewed independently of the role.
- **Compliance**: supports common CIS AWS Foundations Benchmark and least-privilege IAM patterns (scoped trust policies, managed-policy reuse, permissions boundaries, bounded `max_session_duration`).

## Security Scanning

We use automated tools to scan for vulnerabilities:

- **Checkov**: Infrastructure as Code security scanning
- **TFLint**: Terraform linting and best practices
- **Trivy**: Container and IaC vulnerability scanning

## Contact

For security-related questions: security@aircloud.pl
