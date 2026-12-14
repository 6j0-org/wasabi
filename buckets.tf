locals {
  # Add a bucket here to create it. Optional keys:
  #   versioning = true|false  (default false; once enabled it can only be suspended)
  #   policy     = <JSON string> bucket policy
  buckets = {
    "wasabi-tfstate"                = { versioning = true }
    "worclustershire-backup"        = {}
    "worclustershire-infra-tfstate" = { versioning = true }
  }
}

resource "aws_s3_bucket" "this" {
  for_each = local.buckets

  bucket = each.key

  # To delete a bucket, first move it (with a moved block) to a separate
  # resource without this guard and with force_destroy = true, and apply. Then
  # remove it and apply again. tofu reads force_destroy from state, so it must
  # be applied before the bucket is removed; it lets tofu empty the bucket.
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "this" {
  for_each = { for k, v in local.buckets : k => v if try(v.versioning, false) }

  bucket = aws_s3_bucket.this[each.key].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_policy" "this" {
  for_each = { for k, v in local.buckets : k => v if try(v.policy, null) != null }

  bucket = aws_s3_bucket.this[each.key].id
  policy = each.value.policy
}
