# dev environment — composes the vpc, iam, and eks modules.

provider "aws" {
  region = var.region

  default_tags {
    tags = local.tags
  }
}

locals {
  tags = {
    Project     = "eks-platform"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

module "vpc" {
  source   = "../../modules/vpc"
  name     = var.cluster_name
  vpc_cidr = var.vpc_cidr
  az_count = 2
  tags     = local.tags
}

module "iam" {
  source = "../../modules/iam"
  name   = var.cluster_name
  tags   = local.tags
}

module "eks" {
  source             = "../../modules/eks"
  cluster_name       = var.cluster_name
  cluster_version    = var.cluster_version
  cluster_role_arn   = module.iam.cluster_role_arn
  node_role_arn      = module.iam.node_role_arn
  private_subnet_ids = module.vpc.private_subnet_ids
  public_subnet_ids  = module.vpc.public_subnet_ids
  node_instance_type = var.node_instance_type
  node_desired       = var.node_desired
  node_min           = var.node_min
  node_max           = var.node_max
  tags               = local.tags
}
