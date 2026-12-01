variable "region" {
  description = "AWS region."
  type        = string
  default     = "eu-west-1"
}

variable "environment" {
  description = "Environment name: dev, staging or prod."
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "single_nat_gateway" {
  description = "One shared NAT gateway (cheap) instead of one per AZ."
  type        = bool
  default     = true
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version. Check which versions are in standard support before applying (see README)."
  type        = string
  default     = "1.35"
}

variable "public_access_cidrs" {
  description = "CIDR blocks allowed to reach the public EKS API endpoint."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "node_instance_types" {
  description = "Instance types for the system node group."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_min_size" {
  description = "Minimum nodes in the system node group."
  type        = number
  default     = 3
}

variable "node_desired_size" {
  description = "Desired nodes in the system node group."
  type        = number
  default     = 3
}

variable "node_max_size" {
  description = "Maximum nodes in the system node group."
  type        = number
  default     = 4
}
