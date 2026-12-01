# Reusable EKS module: managed control plane + a small On-Demand "system" node group.
# Application capacity is added later by Karpenter (Phase 4); this node group only
# has to be big enough to run cluster add-ons, Karpenter itself, ArgoCD and monitoring.

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  vpc_id     = var.vpc_id
  subnet_ids = var.private_subnet_ids # workers and control-plane ENIs stay private

  # API endpoint: reachable from the internet (so Codespaces can run kubectl) but
  # every call still needs valid AWS IAM credentials. Tighten the CIDRs in prod.
  endpoint_public_access       = true
  endpoint_private_access      = true
  endpoint_public_access_cidrs = var.public_access_cidrs

  # The IAM identity that runs Terraform becomes cluster admin (via EKS access entries).
  enable_cluster_creator_admin_permissions = true

  # IRSA: lets pods assume IAM roles through the cluster's OIDC provider.
  enable_irsa = true

  # Control-plane logs go to CloudWatch (useful evidence for the security story).
  enabled_log_types = ["api", "audit", "authenticator"]

  # Managed add-ons. vpc-cni and the pod identity agent must exist before nodes join.
  addons = {
    coredns = {}
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
    eks-pod-identity-agent = {
      before_compute = true
    }
    # Needed by the HPA in Phase 4.
    metrics-server = {}
  }

  eks_managed_node_groups = {
    system = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = var.node_instance_types
      capacity_type  = "ON_DEMAND"

      min_size     = var.node_min_size
      max_size     = var.node_max_size
      desired_size = var.node_desired_size

      labels = {
        role = "system"
      }

      # Lets you open a shell on a node through AWS Systems Manager, with no SSH keys.
      iam_role_additional_policies = {
        AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
      }
    }
  }

  # Karpenter discovers the node security group by this tag (used in Phase 4).
  node_security_group_tags = {
    "karpenter.sh/discovery" = var.cluster_name
  }

  tags = var.tags
}
