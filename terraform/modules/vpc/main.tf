# Reusable VPC module: 3 public + 3 private subnets across 3 AZs,
# tagged so EKS, the AWS Load Balancer Controller and Karpenter can discover them.

locals {
  # /20 private subnets (4,096 addresses each) - pods need lots of IPs.
  private_subnets = [for i, az in var.azs : cidrsubnet(var.cidr, 4, i)]

  # /24 public subnets (256 addresses each) - only load balancers and NAT live here.
  public_subnets = [for i, az in var.azs : cidrsubnet(var.cidr, 8, i + 48)]
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = var.name
  cidr = var.cidr
  azs  = var.azs

  private_subnets = local.private_subnets
  public_subnets  = local.public_subnets

  # Private subnets reach the internet through NAT.
  # single_nat_gateway = true  -> one shared NAT (cheap, used in dev and staging)
  # single_nat_gateway = false -> one NAT per AZ (highly available, used in prod)
  enable_nat_gateway     = true
  single_nat_gateway     = var.single_nat_gateway
  one_nat_gateway_per_az = !var.single_nat_gateway

  enable_dns_hostnames = true
  enable_dns_support   = true

  # Tells the AWS Load Balancer Controller where to place internet-facing ALBs.
  public_subnet_tags = {
    "kubernetes.io/role/elb"                    = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }

  # Tells it where to place internal load balancers, and tells Karpenter
  # which subnets it may launch nodes into.
  private_subnet_tags = {
    "kubernetes.io/role/internal-elb"           = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    "karpenter.sh/discovery"                    = var.cluster_name
  }

  tags = var.tags
}

# Free S3 gateway endpoint: image layers and S3 traffic skip the NAT gateway,
# which cuts NAT data charges.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = module.vpc.vpc_id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = module.vpc.private_route_table_ids

  tags = merge(var.tags, { Name = "${var.name}-s3" })
}
