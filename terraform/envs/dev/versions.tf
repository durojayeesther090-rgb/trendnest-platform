terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Remote state in S3 with native locking (no DynamoDB table needed).
  # The bucket name is passed at init time:
  #   terraform init -backend-config="bucket=<state bucket from bootstrap>"
  backend "s3" {
    key          = "dev/network/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}
