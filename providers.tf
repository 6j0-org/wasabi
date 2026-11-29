# Wasabi is S3- and IAM-compatible, so we use the AWS provider pointed at
# Wasabi endpoints. IAM and STS are global; S3 is regional.
provider "aws" {
  region = "us-west-1"

  endpoints {
    s3  = "https://s3.us-west-1.wasabisys.com"
    iam = "https://iam.wasabisys.com"
    sts = "https://sts.wasabisys.com"
  }

  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_region_validation      = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}

# Wasabi's global IAM/STS endpoints require requests signed for us-east-1.
provider "aws" {
  alias  = "iam"
  region = "us-east-1"

  endpoints {
    iam = "https://iam.wasabisys.com"
    sts = "https://sts.wasabisys.com"
  }

  skip_credentials_validation = true
  skip_region_validation      = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}
