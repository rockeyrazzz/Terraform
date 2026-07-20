locals {
  azs = ["${var.aws_region}a", "${var.aws_region}b", "${var.aws_region}c"]

  private_subnet_names = [
  for i in range(length(var.private_subnets_cidr)) :
  i < length(local.azs)
  ? "${var.vpc_name}-${var.private_subnet_suffix}-${local.azs[i]}"
  : "${var.vpc_name}-${var.private_subnet_suffix}-rds-${local.azs[i % length(local.azs)]}"
]


  public_subnet_names = [
    for az in local.azs : "${var.vpc_name}-${var.public_subnet_suffix}-${az}"
  ]
}

module "vpc" {
  source = "terraform-aws-modules/vpc/aws"
  version = "6.5.0"

  name = var.vpc_name
  cidr = var.vpc_cidr

  azs                  = local.azs
  private_subnets      = var.private_subnets_cidr
  public_subnets       = var.public_subnets_cidr
  private_subnet_names = local.private_subnet_names
  public_subnet_names  = local.public_subnet_names

  enable_nat_gateway   = true
  single_nat_gateway   = true
  enable_dns_hostnames = true
  enable_dns_support   = true
}