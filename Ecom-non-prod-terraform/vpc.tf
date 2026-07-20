module "ecom-dev-vpc" {
  source               = "../terraform-modules/vpc"
  aws_region           = var.aws_region
  vpc_name             = var.vpc_name
  vpc_cidr             = var.vpc_cidr
  private_subnets_cidr = var.private_subnets_cidr
  public_subnets_cidr  = var.public_subnets_cidr
}
