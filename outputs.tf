# AWS IAM Module Outputs

output "role_arns" {
  description = "Map of logical role name to the created IAM role's ARN."
  value = {
    for role_key, role in aws_iam_role.this : role_key => role.arn
  }
}

output "role_names" {
  description = "Map of logical role name to the created IAM role's name."
  value = {
    for role_key, role in aws_iam_role.this : role_key => role.name
  }
}

output "custom_policy_arns" {
  description = "Map of logical role name to the ARN of its custom managed policy. Only populated for roles that defined inline_policy_json."
  value = {
    for role_key, policy in aws_iam_policy.custom : role_key => policy.arn
  }
}
