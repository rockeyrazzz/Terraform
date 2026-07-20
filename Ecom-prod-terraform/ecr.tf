module "ecr" {
  source = "../terraform-modules/ecr"

  repositories = var.ecr_repositories
  environment  = var.aws_env
  tags         = var.tags
}