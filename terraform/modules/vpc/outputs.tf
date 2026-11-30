output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC."
  value       = module.vpc.vpc_cidr_block
}

output "private_subnet_ids" {
  description = "IDs of the three private subnets (worker nodes and pods)."
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "IDs of the three public subnets (load balancers and NAT)."
  value       = module.vpc.public_subnets
}

output "azs" {
  description = "Availability Zones used."
  value       = var.azs
}

output "nat_public_ips" {
  description = "Public IPs of the NAT gateway(s)."
  value       = module.vpc.nat_public_ips
}
