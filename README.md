# TrendNest Platform

A highly available, autoscaling, production-grade Kubernetes platform on AWS EKS, built with Terraform, GitHub Actions and ArgoCD.

> **Business story:** TrendNest, a Lagos online fashion marketplace, lost an estimated NGN 18M when a single VM crashed under 12x Black Friday traffic. This project rebuilds the platform to survive traffic spikes, node failures and the loss of a whole Availability Zone with no customer-visible outage.

**Status:** Phase 1 (network foundation) in progress.

## Repository layout

```
terraform/
  bootstrap/   one-time S3 bucket for Terraform state
  modules/vpc/ reusable VPC module (3 public + 3 private subnets, 3 AZs)
  envs/dev/    dev environment
app/           sample storefront (coming in Phase 3)
k8s/           Kubernetes manifests (coming in Phase 3)
docs/          diagrams, ADRs, runbooks, screenshots
```

## Phase 1: network foundation

### Prerequisites

- AWS account with a **billing alarm set**
- AWS CLI configured (`aws sts get-caller-identity` works)
- Terraform 1.10 or newer (`terraform -version`)

### Step 1: create the state bucket (once)

```bash
cd terraform/bootstrap
terraform init
terraform apply
```

Type `yes` when asked. Copy the `state_bucket` value from the output.

### Step 2: build the dev VPC

```bash
cd ../envs/dev
terraform init -backend-config="bucket=<state_bucket from step 1>"
terraform plan
terraform apply
```

### Step 3: verify

```bash
terraform output
```

You should see one VPC, 3 private subnets, 3 public subnets, 3 different AZs and one NAT IP. In the AWS console, open **VPC > Subnets** and confirm the `kubernetes.io/role/elb` and `karpenter.sh/discovery` tags. Take a screenshot for `docs/screenshots/`.

### Step 4: destroy when finished (every session)

```bash
terraform destroy
```

Do not destroy `bootstrap/`. It holds the state for every environment and is protected against deletion.

## Cost note

The NAT gateway costs about $0.045 per hour plus data while the dev VPC is up. Destroy at the end of every session.
