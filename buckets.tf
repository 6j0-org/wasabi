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

  lifecycle {
    prevent_destroy = true
  }
}

# Buckets being deleted. Deleting one takes two applies:
#   1. Move it here (with a moved block) so it leaves the prevent_destroy guard
#      above, and apply. That records force_destroy = true in state, which lets
#      tofu empty the bucket before deleting it.
#   2. Remove it from this set, along with its moved block, and apply.
resource "aws_s3_bucket" "retiring" {
  for_each = toset([
    "worclustershire-loki-chunks",
    "worclustershire-loki-ruler",
  ])

  bucket        = each.key
  force_destroy = true
}

moved {
  from = aws_s3_bucket.this["worclustershire-loki-chunks"]
  to   = aws_s3_bucket.retiring["worclustershire-loki-chunks"]
}

moved {
  from = aws_s3_bucket.this["worclustershire-loki-ruler"]
  to   = aws_s3_bucket.retiring["worclustershire-loki-ruler"]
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
