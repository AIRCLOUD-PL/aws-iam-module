# AWS IAM Role Module
# Creates IAM roles from a map, with trust policies built from structured
# principals (not hand-written JSON), existing managed-policy attachment,
# and optional custom policies turned into standalone, reusable managed
# policies rather than truly-inline role policies.

locals {
  # Trust policy per role, built via jsonencode from assume_role_principals.
  # Deliberately built here with jsonencode (not the aws_iam_policy_document
  # data source) to keep this module self-contained without an extra
  # data-source indirection per role.
  trust_policies = {
    for role_key, role in var.roles : role_key => jsonencode({
      Version = "2012-10-17"
      Statement = [
        for principal in role.assume_role_principals : {
          Effect = "Allow"
          Principal = {
            (principal.type) = principal.identifiers
          }
          Action = "sts:AssumeRole"
        }
      ]
    })
  }

  # role_key x managed_policy_arn pairs, flattened for a single for_each.
  managed_policy_attachments = {
    for pair in flatten([
      for role_key, role in var.roles : [
        for policy_arn in role.managed_policy_arns : {
          key        = "${role_key}-${policy_arn}"
          role_key   = role_key
          policy_arn = policy_arn
        }
      ]
    ]) : pair.key => pair
  }

  # Roles that define a custom policy document to turn into a managed policy.
  custom_policy_roles = {
    for role_key, role in var.roles : role_key => role
    if role.inline_policy_json != null
  }
}

# ===================================================================
# IAM ROLES
# ===================================================================

resource "aws_iam_role" "this" {
  for_each = var.roles

  name                 = each.key
  assume_role_policy   = local.trust_policies[each.key]
  permissions_boundary = each.value.permissions_boundary_arn
  max_session_duration = each.value.max_session_duration

  tags = merge(var.tags, each.value.tags)
}

# ===================================================================
# EXISTING MANAGED POLICY ATTACHMENTS
# ===================================================================

resource "aws_iam_role_policy_attachment" "managed" {
  for_each = local.managed_policy_attachments

  role       = aws_iam_role.this[each.value.role_key].name
  policy_arn = each.value.policy_arn
}

# ===================================================================
# CUSTOM MANAGED POLICIES (from inline_policy_json)
#
# A custom policy document is created as a standalone aws_iam_policy
# (customer managed policy) rather than a truly-inline aws_iam_role_policy.
# Customer managed policies are generally preferable here: they are visible
# and auditable independently of the role, show their own attachment
# history and version history, and can be reused across multiple roles if
# needed later. A truly-inline policy is tied 1:1 to the role and disappears
# with it, which trades that visibility/reuse for marginally simpler
# cleanup - not the right default for this module.
# ===================================================================

resource "aws_iam_policy" "custom" {
  for_each = local.custom_policy_roles

  name   = "${each.key}-custom"
  policy = each.value.inline_policy_json

  tags = merge(var.tags, each.value.tags)
}

resource "aws_iam_role_policy_attachment" "custom" {
  for_each = local.custom_policy_roles

  role       = aws_iam_role.this[each.key].name
  policy_arn = aws_iam_policy.custom[each.key].arn
}
