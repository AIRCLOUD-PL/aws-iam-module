# Contributing to aws-iam-module

## 🤝 Welcome Contributors!

Thank you for your interest in contributing to our enterprise-grade AWS Terraform modules! This guide will help you get started.

## 📋 Prerequisites

- **Terraform**: >= 1.5.0
- **AWS CLI**: Latest version
- **Git**: Latest version
- **Valid AWS account** with appropriate IAM permissions (`iam:CreateRole`, `iam:CreatePolicy`, `iam:AttachRolePolicy`, etc.)

## 🏗️ Development Environment Setup

### 1. Clone the Repository
```bash
git clone https://github.com/AIRCLOUD-PL/aws-iam-module.git
cd aws-iam-module
```

### 2. Set Up AWS Credentials
```bash
# Method 1: AWS CLI
aws configure
aws sts get-caller-identity

# Method 2: Environment Variables (CI / automation)
export AWS_ACCESS_KEY_ID="your-access-key-id"
export AWS_SECRET_ACCESS_KEY="your-secret-access-key"
export AWS_DEFAULT_REGION="eu-west-1"
```

### 3. Test Environment
```bash
# Validate the module
terraform init -backend=false
terraform validate

# Validate the examples
cd examples/basic-role
terraform init -backend=false
terraform validate
```

## 📝 Contribution Workflow

### 1. Create Feature Branch
```bash
git checkout -b feature/your-feature-name
```

### 2. Make Changes
- Follow our coding standards
- Add tests for new functionality
- Update documentation

### 3. Run Tests Locally
```bash
# Validate Terraform
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

### 4. Submit Pull Request
- Fill out PR template completely
- Ensure all checks pass
- Request review from appropriate team

## 🎯 Types of Contributions

### 🐛 Bug Fixes
- Fix security vulnerabilities
- Resolve Terraform validation issues
- Improve test reliability

### ✨ New Features
- Add new trust-policy or policy-attachment patterns
- Enhance existing module inputs/outputs
- Improve security compliance

### 📚 Documentation
- Update README files
- Improve code comments
- Add usage examples

### 🧪 Testing
- Add test coverage
- Improve test reliability
- Add security tests

## 📐 Coding Standards

### Terraform Code
```hcl
# Use descriptive resource names and explicit trust-policy principals
resource "aws_iam_role" "this" {
  for_each = var.roles

  name                 = each.key
  assume_role_policy   = local.trust_policies[each.key]
  max_session_duration = each.value.max_session_duration

  tags = merge(var.tags, each.value.tags)
}
```

## 🔒 Security Guidelines

### Security Requirements
- ✅ Build every trust policy from explicit `assume_role_principals` — never accept a hand-written wildcard `Principal`
- ✅ Prefer attaching existing AWS/customer managed policies (`managed_policy_arns`) over creating new ones
- ✅ When a custom policy is genuinely needed, create it as a standalone `aws_iam_policy` (not a truly-inline `aws_iam_role_policy`) so it stays visible and reusable
- ✅ Make `permissions_boundary_arn` and `max_session_duration` explicit rather than relying on provider defaults
- ✅ Follow the CIS AWS Foundations Benchmark and AWS IAM best practices

### Security Testing
- All modules must pass security compliance tests
- Regular vulnerability scanning required
- Security audit before major releases

## 📊 Module Structure

This module follows this structure:
```
aws-iam-module/
├── main.tf              # Main resources
├── variables.tf         # Input variables
├── outputs.tf           # Output values
├── versions.tf          # Provider versions
├── README.md            # Module documentation
├── SECURITY.md          # Security considerations
├── examples/
│   ├── basic-role/        # Single EC2-trusted role, one managed policy
│   └── complete-roles/    # Cross-account trust, custom policy, permissions boundary
└── .github/workflows/   # CI/CD pipeline
```

## 🧪 Testing Requirements

### Unit Tests
- Test all module functionality
- Validate security configurations
- Check compliance requirements

### Integration Tests
- Multi-environment testing
- Cross-module compatibility
- End-to-end scenarios

### Security Tests
- Trust-policy principal validation
- Managed-policy attachment verification
- Permissions-boundary enforcement checks

## 📋 Pull Request Checklist

Before submitting your PR, ensure:

- [ ] **Code Quality**
  - [ ] Terraform code validates successfully
  - [ ] All tests pass locally
  - [ ] Code follows style guidelines

- [ ] **Documentation**
  - [ ] README updated (if applicable)
  - [ ] Code comments added
  - [ ] Examples provided
  - [ ] CHANGELOG updated

- [ ] **Security**
  - [ ] Security review completed
  - [ ] No secrets in code
  - [ ] Compliance requirements met
  - [ ] Security tests added

- [ ] **Testing**
  - [ ] New tests for new functionality
  - [ ] Existing tests still pass
  - [ ] Test coverage maintained
  - [ ] Integration tests updated

## 🎖️ Recognition

Contributors will be recognized in:
- Release notes
- Repository contributors section
- Annual contributor appreciation
- Technical blog posts (with permission)

## 📞 Getting Help

### Communication Channels
- **GitHub Issues**: Bug reports and feature requests
- **GitHub Discussions**: General questions and ideas
- **Slack**: `#aws-modules` channel (internal)
- **Email**: aws-modules@aircloud.pl

### Code Review Process
1. **Automated Checks**: CI/CD pipeline runs automatically
2. **Peer Review**: At least 2 approvals required
3. **Security Review**: Security team review for sensitive changes
4. **Maintainer Approval**: Final approval from module maintainers

## 🏆 Contributor Levels

### 🌟 Contributor
- Submit PRs and issues
- Participate in discussions
- Help with documentation

### 🚀 Regular Contributor
- Consistent contributions
- Help review other PRs
- Mentor new contributors

### 👑 Maintainer
- Module ownership
- Release management
- Strategic planning

## 📜 Code of Conduct

We follow the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). Please read and follow these guidelines to ensure a welcoming environment for all contributors.

## 📄 License

By contributing, you agree that your contributions will be licensed under the same license as this project.

---

**Happy Contributing!** 🎉

For questions or assistance, don't hesitate to reach out to our maintainers or open an issue.
