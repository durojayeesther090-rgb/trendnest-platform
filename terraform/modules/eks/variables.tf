variable "cluster_name" {
  description = "EKS cluster name, e.g. trendnest-dev. Must match the subnet tags set by the VPC module."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version. Pick one in STANDARD support (older versions cost extra)."
  type        = string
}

variable "vpc_id" {
  description = "VPC to build the cluster in."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs (one per AZ) for worker nodes."
  type        = list(string)
}

variable "public_access_cidrs" {
  description = "CIDR blocks allowed to reach the public API endpoint. IAM auth is still required."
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

variable "tags" {
  description = "Extra tags for all resources in the module."
  type        = map(string)
  default     = {}
}
