# Data sources to lookup application subnets by name
data "aws_subnet" "app_subnets_list" {
  for_each = toset(var.app_subnet_names)
  filter {
    name   = "tag:Name"
    values = [each.value]
  }
  filter {
    name   = "vpc-id"
    values = [module.ecom-dev-vpc.vpc_id]
  }
}

# UAT: Lookup application subnets by Name tag  ✅ FIXED
data "aws_subnet" "uat_app_subnets_list" {
  for_each = toset(var.uat_app_subnet_names)

  filter {
    name   = "tag:Name"
    values = [each.value]
  }

  filter {
    name   = "vpc-id"
    values = [module.ecom-dev-vpc.vpc_id]
  }
}

#   depends_on = [module.ecom-dev-vpc, data.aws_subnet.app_subnets_list]

locals {
  app_subnet_ids = [
    for name in sort(var.app_subnet_names) : data.aws_subnet.app_subnets_list[name].id
  ]
}

locals {
  uat_app_subnet_ids = [
    for name in sort(var.uat_app_subnet_names) : data.aws_subnet.uat_app_subnets_list[name].id
  ]
}
module "eks" {
  source                  = "../terraform-modules/eks"
  cluster_name            = var.cluster_name
  k8s_version             = var.k8s_version
  node_group_ami_type     = var.node_group_ami_type
  eks_private_subnet_ids  = local.app_subnet_ids
  endpoint_public_access  = var.endpoint_public_access
  endpoint_private_access = var.endpoint_private_access
  node_groups             = var.node_groups
  region                  = var.aws_region
  vpc_id                  = module.ecom-dev-vpc.vpc_id
  storage_class_name      = var.storage_class_name
  volume_size             = var.volume_size
  admins                  = var.eks_admins
  viewers                 = var.eks_viewers

  # ✅ Install cluster-wide addons for DEV
  enable_alb_controller    = true
  enable_external_secrets  = true
  enable_storage_class_gp3 = true

  # Use default providers (DEV cluster)
  providers = {
    kubernetes = kubernetes
    helm       = helm
  }
  #   depends_on            = [module.vpc, data.aws_subnet.app_subnets_list]
}


module "uat_eks" {
  source                   = "../terraform-modules/eks"
  cluster_name             = var.uat_cluster_name
  coredns_addon_version    = var.coredns_addon_version
  vpc_cni_addon_version    = var.vpc_cni_addon_version
  ebs_csi_addon_version    = var.ebs_csi_addon_version
  eks_node_release_version = var.eks_node_release_version
  kube_proxy_addon_version = var.kube_proxy_addon_version
  k8s_version              = var.uat_k8s_version
  node_group_ami_type      = var.uat_node_group_ami_type
  eks_private_subnet_ids   = local.uat_app_subnet_ids
  endpoint_public_access   = var.uat_endpoint_public_access
  endpoint_private_access  = var.uat_endpoint_private_access
  node_groups              = var.uat_node_groups
  region                   = var.aws_region
  vpc_id                   = module.ecom-dev-vpc.vpc_id
  volume_size              = var.uat_volume_size
  admins                   = var.uat_eks_admins
  viewers                  = var.uat_eks_viewers
  

  # ✅ Install cluster-wide addons for UAT
  # Now that UAT cluster is created, enable all addons
  enable_alb_controller    = true
  enable_external_secrets  = true
  enable_storage_class_gp3 = true

  # Use UAT provider aliases to connect to UAT cluster
  providers = {
    kubernetes = kubernetes.uat
    helm       = helm.uat
  }

  # Wait for DEV cluster Helm releases to be fully deployed first
  depends_on = [
    module.eks
  ]
  #   depends_on            = [module.vpc, data.aws_subnet.app_subnets_list]
}