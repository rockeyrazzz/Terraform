terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.28.0"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.38"
    }

    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.1"
    }
  }

  required_version = "~> 1.14.0"
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      ManagedBy = "terraform"
    }
  }
}

# ===== DEV Cluster Providers =====
data "aws_eks_cluster_auth" "cluster" {
  name = module.eks.cluster_name
}

data "aws_eks_cluster_auth" "uat_cluster" {
  name = module.uat_eks.cluster_name
}

data "aws_caller_identity" "current" {}

# Default Helm provider for DEV cluster
provider "helm" {
  kubernetes = {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
    token                  = data.aws_eks_cluster_auth.cluster.token
  }
}

# Helm provider alias for UAT cluster
provider "helm" {
  alias = "uat"
  kubernetes = {
    host                   = module.uat_eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.uat_eks.cluster_certificate_authority_data)
    token                  = data.aws_eks_cluster_auth.uat_cluster.token
  }
}

# Default Kubernetes provider for DEV cluster
provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
  token                  = data.aws_eks_cluster_auth.cluster.token
}

# Kubernetes provider alias for UAT cluster
provider "kubernetes" {
  alias                  = "uat"
  host                   = module.uat_eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.uat_eks.cluster_certificate_authority_data)
  token                  = data.aws_eks_cluster_auth.uat_cluster.token
}
