# The root user is intentionally not managed here.

locals {
  # user name => list of policies to attach. Each entry is either a key of
  # local.policies or a full ARN (e.g. a Wasabi-managed policy).
  users = {
    tofu = ["arn:aws:iam::aws:policy/AdministratorAccess"]
  }

  # policy name => JSON policy document.
  policies = {}

  user_policy_attachments = merge([
    for user, pols in local.users : {
      for p in pols : "${user}/${p}" => { user = user, policy = p }
    }
  ]...)
}

resource "aws_iam_user" "this" {
  provider = aws.iam
  for_each = local.users

  name = each.key

  # TODO: Restore this guard after the apply that deletes the loki user.
  # prevent_destroy also blocks removing one user from local.users, so it has
  # to be off while deleting a user on purpose.
  # lifecycle {
  #   # Guard against accidental deletion; removing the tofu user would lock
  #   # tofu out.
  #   prevent_destroy = true
  # }
}

resource "aws_iam_policy" "this" {
  provider = aws.iam
  for_each = local.policies

  name   = each.key
  policy = each.value
}

resource "aws_iam_user_policy_attachment" "this" {
  provider = aws.iam
  for_each = local.user_policy_attachments

  user       = aws_iam_user.this[each.value.user].name
  policy_arn = startswith(each.value.policy, "arn:") ? each.value.policy : aws_iam_policy.this[each.value.policy].arn
}
