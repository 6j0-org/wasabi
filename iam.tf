# The root user is intentionally not managed here.

locals {
  # user name => list of policies to attach. Each entry is either a key of
  # local.policies or a full ARN (e.g. a Wasabi-managed policy).
  users = {
    loki = ["loki"]
    tofu = ["arn:aws:iam::aws:policy/AdministratorAccess"]
  }

  policies = {
    loki = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Sid    = "ListLokiBuckets"
          Effect = "Allow"
          Action = [
            "s3:ListBucket",
            "s3:ListBucketMultipartUploads",
            "s3:GetBucketLocation",
          ]
          Resource = [
            aws_s3_bucket.this["worclustershire-loki-chunks"].arn,
            aws_s3_bucket.this["worclustershire-loki-ruler"].arn,
          ]
        },
        {
          Sid    = "ReadWriteLokiObjects"
          Effect = "Allow"
          Action = [
            "s3:GetObject",
            "s3:PutObject",
            "s3:DeleteObject",
            "s3:AbortMultipartUpload",
            "s3:ListMultipartUploadParts",
          ]
          Resource = [
            "${aws_s3_bucket.this["worclustershire-loki-chunks"].arn}/*",
            "${aws_s3_bucket.this["worclustershire-loki-ruler"].arn}/*",
          ]
        },
      ]
    })
  }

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

  lifecycle {
    # Guard against accidental deletion; removing the tofu user would lock
    # tofu out. Remove this temporarily to delete a user on purpose.
    prevent_destroy = true
  }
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
