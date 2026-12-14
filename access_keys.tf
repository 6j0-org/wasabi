# Existing access keys are imported so tofu tracks them. Their secrets can't be
# recovered on import, so no secret ends up in state.
#
# Creating a NEW key here would put its secret in state in plaintext. Prefer
# creating keys with the CLI or console, then adding an entry below and running
# `tofu import 'aws_iam_access_key.this["<name>"]' <access key ID>`.
#
# Optional keys:
#   status = "Active"|"Inactive"  (default "Active"; set "Inactive" to disable a
#                                  key during rotation before removing it)
locals {
  access_keys = {
    "tofu-2026-11" = { user = "tofu" }
  }
}

resource "aws_iam_access_key" "this" {
  provider = aws.iam
  for_each = local.access_keys

  user   = aws_iam_user.this[each.value.user].name
  status = try(each.value.status, "Active")
}
