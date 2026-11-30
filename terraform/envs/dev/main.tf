provider "aws" {
  region = var.region

  # Every resource gets these tags automatically (useful for cost tracking and cleanup).
  default_tags {
    tags = {
      project     = "trendnest"
      environment = var.environment
      managedby   = "terraform"
    }
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  name = "trendnest-${var.environment}"
  azs  = slice(data.aws_availability_zones.available.names, 0, 3)
}

module "vpc" {
  source = "../../modules/vpc"

  name               = local.name
  cluster_name       = local.name
  region             = var.region
  cidr               = var.vpc_cidr
  azs                = local.azs
  single_nat_gateway = var.single_nat_gateway
}
