# AWS IAM Module Variables

variable "roles" {
  description = <<-EOT
    Map of IAM roles to create, keyed by the logical role name (used as the IAM role name).

    Each entry supports:
      - assume_role_principals: list of trust-policy principals, each with:
          - type: the AWS principal type, e.g. "Service" or "AWS" (also "Federated" or "CanonicalUser").
          - identifiers: list of identifiers for that principal type, e.g.
            ["ec2.amazonaws.com"] for a Service principal, or
            ["arn:aws:iam::123456789012:root"] for a cross-account AWS principal.
        The module builds the role's trust policy (assume_role_policy) from this list via
        jsonencode, so callers never hand-write trust-policy JSON for the common case.
      - managed_policy_arns: existing AWS-managed or customer-managed policy ARNs to attach
        to the role (e.g. "arn:aws:iam::aws:policy/ReadOnlyAccess"). Optional, defaults to [].
      - inline_policy_json: a policy document (as a JSON string) to create as a NEW customer
        managed policy (aws_iam_policy) and attach to the role. This is deliberately NOT a
        truly-inline aws_iam_role_policy: a standalone managed policy stays visible in IAM,
        can be reused, and shows its own attachment history. Optional, defaults to null.
      - permissions_boundary_arn: ARN of a managed policy to use as the role's permissions
        boundary. Optional, defaults to null.
      - max_session_duration: maximum session duration (seconds) for role credentials.
        Optional, defaults to 3600.
      - tags: additional tags merged with var.tags for this role. Optional, defaults to {}.
  EOT
  type = map(object({
    assume_role_principals = list(object({
      type        = string
      identifiers = list(string)
    }))
    managed_policy_arns      = optional(list(string), [])
    inline_policy_json       = optional(string, null)
    permissions_boundary_arn = optional(string, null)
    max_session_duration     = optional(number, 3600)
    tags                     = optional(map(string), {})
  }))

  validation {
    condition     = length(var.roles) > 0
    error_message = "At least one role must be specified in var.roles."
  }

  validation {
    condition = alltrue([
      for role_key, role in var.roles : length(role.assume_role_principals) > 0
    ])
    error_message = "Every role must declare at least one entry in assume_role_principals."
  }

  validation {
    condition = alltrue([
      for role_key, role in var.roles :
      role.max_session_duration >= 3600 && role.max_session_duration <= 43200
    ])
    error_message = "max_session_duration must be between 3600 and 43200 seconds (AWS IAM limits)."
  }
}

variable "tags" {
  description = "Tags applied to every resource created by this module, merged with each role's own tags."
  type        = map(string)
  default     = {}
}
