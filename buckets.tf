locals {
  # Add a bucket here to create it. Optional keys:
  #   versioning = true|false  (default false; once enabled it can only be suspended)
  #   policy     = <JSON string> bucket policy
  buckets = {
    "wasabi-tfstate"                = { versioning = true }
    "worclustershire-backup"        = {}
    "worclustershire-infra-tfstate" = { versioning = true }
    "worclustershire-loki-chunks"   = {}
    "worclustershire-loki-ruler"    = {}
  }
}

resource "aws_s3_bucket" "this" {
  for_each = local.buckets

  bucket = each.key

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
