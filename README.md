<p align="center">
  <a href="https://aircloud.com.pl"><img src=".github/assets/banner.png" alt="AIRCLOUD: DevOps, cloud and AI engineering" width="100%"></a>
</p>

# aws-iam-module

**AWS IAM role Terraform module — parameterised, aws 6.x, CI-validated.**

[![CI](https://github.com/AIRCLOUD-PL/aws-iam-module/actions/workflows/ci.yml/badge.svg)](https://github.com/AIRCLOUD-PL/aws-iam-module/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/AIRCLOUD-PL/aws-iam-module?sort=semver)](https://github.com/AIRCLOUD-PL/aws-iam-module/releases)

This Terraform module creates AWS IAM roles from a map: a trust policy built from structured principals, existing managed-policy attachments, and an optional custom policy turned into its own reusable managed policy.

## Features

- **Multiple roles in one call**: a `roles` map manages any number of IAM roles, each with its own trust policy, attachments and settings.
- **No hand-written trust-policy JSON**: `assume_role_principals` (a list of `{ type, identifiers }`, e.g. `type = "Service"`, `identifiers = ["ec2.amazonaws.com"]`, or `type = "AWS"`, `identifiers = ["arn:aws:iam::123456789012:root"]`) is turned into the role's `assume_role_policy` via `jsonencode`.
- **Existing managed policies**: `managed_policy_arns` attaches any number of AWS-managed or customer-managed policies already in your account.
- **Custom policies as first-class managed policies**: `inline_policy_json` creates a new, standalone `aws_iam_policy` and attaches it — never a truly-inline `aws_iam_role_policy` (see [Design notes](#design-notes)).
- **Permissions boundaries and session duration**: `permissions_boundary_arn` and `max_session_duration` are explicit per-role inputs.

## Usage

Pin the module to a release tag:

```hcl
module "iam_roles" {
  source = "git::https://github.com/AIRCLOUD-PL/aws-iam-module.git?ref=v1.0.0"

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
}
```

All inputs and outputs are listed in the generated reference below ([Inputs](#inputs), [Outputs](#outputs)). Worked examples live in [`examples/`](examples/).

## Design notes

### Building the trust policy

The trust policy (`assume_role_policy`) is built with a plain `jsonencode(...)` expression in `locals`, from the caller's `assume_role_principals`, rather than with the `aws_iam_policy_document` data source. Either approach validates and produces an equivalent JSON document; `jsonencode` was chosen here to keep the module self-contained — one less data source per role, and the whole trust-policy shape is visible in one `locals` block instead of being spread across `data` blocks evaluated per role. The trade-off: `aws_iam_policy_document` gives you `sid`, `condition` blocks and policy merging for free, none of which this v1.0.0 scope needs — callers who need conditioned trust policies (e.g. `sts:ExternalId`) can still pass an arbitrary role with a future `assume_role_policy_json` escape hatch, which is intentionally left out of v1.0.0 to keep `assume_role_principals` the one way to express trust for the common case.

### Custom policy vs. truly-inline policy

`inline_policy_json` creates a **new customer managed policy** (`aws_iam_policy`) and attaches it with `aws_iam_role_policy_attachment`, not a truly-inline, role-bound policy (`aws_iam_role_policy`). Customer managed policies are generally preferable:

- they are visible and auditable independently of the role (their own ARN, their own entry in IAM, their own version history);
- they can be reused across multiple roles later without duplicating the document;
- they show their own attachment history, which a truly-inline policy does not.

The trade-off is lifecycle: a truly-inline policy is deleted automatically with its role, while a customer managed policy created here is a separate resource that Terraform manages and destroys explicitly. For v1.0.0 this module does **not** support truly-inline `aws_iam_role_policy` resources — if you need that, attach it outside this module.

## Security Features

- **No implicit principals**: trust policies are built only from the principals you declare in `assume_role_principals` — there is no default or wildcard `Principal`.
- **Explicit permissions boundaries**: `permissions_boundary_arn` is a first-class, per-role input, never inferred.
- **Bounded session duration**: `max_session_duration` is validated against AWS IAM's own 3600–43200 second range.
- **Auditable custom policies**: see [Design notes](#design-notes) — custom policy documents become standalone, reviewable managed policies instead of disappearing into a role.

## Examples

See the [examples](./examples/) directory for complete usage examples:

- [Basic Role](./examples/basic-role/) — a single EC2-service-trusted role with one AWS-managed policy attached.
- [Complete Roles](./examples/complete-roles/) — a cross-account trusted role, a role with a custom policy built from `inline_policy_json`, and a role with a permissions boundary.

## Contributing

Please read our [contributing guidelines](CONTRIBUTING.md) before submitting pull requests.

## License

This module is licensed under the MIT License. See [LICENSE](LICENSE) for details.

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.75.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_iam_policy.custom](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.custom](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.managed](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_roles"></a> [roles](#input\_roles) | Map of IAM roles to create, keyed by the logical role name (used as the IAM role name).<br/><br/>Each entry supports:<br/>  - assume\_role\_principals: list of trust-policy principals, each with:<br/>      - type: the AWS principal type, e.g. "Service" or "AWS" (also "Federated" or "CanonicalUser").<br/>      - identifiers: list of identifiers for that principal type, e.g.<br/>        ["ec2.amazonaws.com"] for a Service principal, or<br/>        ["arn:aws:iam::123456789012:root"] for a cross-account AWS principal.<br/>    The module builds the role's trust policy (assume\_role\_policy) from this list via<br/>    jsonencode, so callers never hand-write trust-policy JSON for the common case.<br/>  - managed\_policy\_arns: existing AWS-managed or customer-managed policy ARNs to attach<br/>    to the role (e.g. "arn:aws:iam::aws:policy/ReadOnlyAccess"). Optional, defaults to [].<br/>  - inline\_policy\_json: a policy document (as a JSON string) to create as a NEW customer<br/>    managed policy (aws\_iam\_policy) and attach to the role. This is deliberately NOT a<br/>    truly-inline aws\_iam\_role\_policy: a standalone managed policy stays visible in IAM,<br/>    can be reused, and shows its own attachment history. Optional, defaults to null.<br/>  - permissions\_boundary\_arn: ARN of a managed policy to use as the role's permissions<br/>    boundary. Optional, defaults to null.<br/>  - max\_session\_duration: maximum session duration (seconds) for role credentials.<br/>    Optional, defaults to 3600.<br/>  - tags: additional tags merged with var.tags for this role. Optional, defaults to {}. | <pre>map(object({<br/>    assume_role_principals = list(object({<br/>      type        = string<br/>      identifiers = list(string)<br/>    }))<br/>    managed_policy_arns      = optional(list(string), [])<br/>    inline_policy_json       = optional(string, null)<br/>    permissions_boundary_arn = optional(string, null)<br/>    max_session_duration     = optional(number, 3600)<br/>    tags                     = optional(map(string), {})<br/>  }))</pre> | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to every resource created by this module, merged with each role's own tags. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_custom_policy_arns"></a> [custom\_policy\_arns](#output\_custom\_policy\_arns) | Map of logical role name to the ARN of its custom managed policy. Only populated for roles that defined inline\_policy\_json. |
| <a name="output_role_arns"></a> [role\_arns](#output\_role\_arns) | Map of logical role name to the created IAM role's ARN. |
| <a name="output_role_names"></a> [role\_names](#output\_role\_names) | Map of logical role name to the created IAM role's name. |
<!-- END_TF_DOCS -->

---

## Part of the AIRCLOUD Terraform module catalog

Browse all modules with usage snippets in the [module catalog](https://aircloud-pl.github.io/) or on [github.com/AIRCLOUD-PL](https://github.com/AIRCLOUD-PL). Built and maintained by [AIRCLOUD](https://aircloud.com.pl): DevOps, cloud and AI engineering. Need a hand with AWS landing zones or platform engineering? See [aircloud.com.pl/consulting](https://aircloud.com.pl/consulting).
