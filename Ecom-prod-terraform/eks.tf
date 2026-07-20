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
  
  depends_on = [module.ecom-dev-vpc]
}

locals {
  app_subnet_ids = [
    for name in sort(var.app_subnet_names) : data.aws_subnet.app_subnets_list[name].id
  ]
}

module "eks" {
  source = "../terraform-modules/eks"
  cluster_name           = var.cluster_name
  k8s_version            = var.k8s_version
  node_group_ami_type    = var.node_group_ami_type
  eks_private_subnet_ids = local.app_subnet_ids
  endpoint_public_access  = var.endpoint_public_access
  endpoint_private_access = var.endpoint_private_access
  kube_proxy_addon_version = var.kube_proxy_addon_version
  # capacity_type           = var.capacity_type
  node_groups             = var.node_groups
  eks_node_release_version = var.eks_node_release_version
  region                  = var.aws_region
  vpc_id                  = module.ecom-dev-vpc.vpc_id
  storage_class_name      = var.storage_class_name
  admins                  = var.eks_admins
  viewers                 = var.eks_viewers
  depends_on              = [module.ecom-dev-vpc, data.aws_subnet.app_subnets_list]
  
} 