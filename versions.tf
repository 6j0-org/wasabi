terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # The state bucket was created by hand (versioning enabled) and is also
  # managed in buckets.tf.
  backend "s3" {
    bucket = "wasabi-tfstate"
    key    = "wasabi/terraform.tfstate"
    region = "us-west-1"

    endpoints = {
      s3 = "https://s3.us-west-1.wasabisys.com"
    }

    use_path_style              = true
    use_lockfile                = true
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
  }
}
