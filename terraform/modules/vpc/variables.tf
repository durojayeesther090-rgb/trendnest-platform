variable "name" {
  description = "Name prefix for the VPC and its resources, e.g. trendnest-dev."
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name. Used in subnet tags so EKS and Karpenter can find the subnets."
  type        = string
}

variable "region" {
  description = "AWS region, used for the S3 gateway endpoint."
  type        = string
}

variable "cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Exactly three Availability Zones to spread subnets across."
  type        = list(string)

  validation {
    condition     = length(var.azs) == 3
    error_message = "Provide exactly three Availability Zones."
  }
}

variable "single_nat_gateway" {
  description = "true = one shared NAT gateway (cheap). false = one NAT gateway per AZ (highly available)."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Extra tags for all resources in the module."
  type        = map(string)
  default     = {}
}
