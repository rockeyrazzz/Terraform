module "secret_manager" {
  source = "../terraform-modules/secret-manager"

  secret_name             = var.rds_secret_name
  recovery_window_in_days = var.rds_secret_recovery_window_in_days
  environment             = var.aws_env
}