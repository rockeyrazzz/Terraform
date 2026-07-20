# Data sources to lookup database subnets by name
data "aws_subnet" "db_subnets_list" {
  for_each = toset(var.db_subnet_names)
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

data "aws_secretsmanager_secret_version" "rds_secret" {
  secret_id = module.secret_manager.secret_arn

  depends_on = [module.secret_manager]
}

locals {
  # Convert to sorted list for consistent ordering
  db_subnet_ids = [
    for name in sort(var.db_subnet_names) : data.aws_subnet.db_subnets_list[name].id
  ]

  db_credentials = jsondecode(
    data.aws_secretsmanager_secret_version.rds_secret.secret_string
  )

  get_db_username = {
    for k in keys(var.rds_databases) :
    k => local.db_credentials[k].username
  }

  get_db_password = {
    for k in keys(var.rds_databases) :
    k => local.db_credentials[k].password
  }
}

module "rds_instances" {
  source                              = "../terraform-modules/rds"
  for_each                            = var.rds_databases
  environment                         = each.value.environment
  snapshot_identifier                 = each.value.snapshot_identifier
  identifier                          = each.key
  engine                              = each.value.engine
  instance_class                      = each.value.instance_class
  engine_version                      = each.value.engine_version
  allocated_storage                   = each.value.allocated_storage
  db_name                             = each.value.db_name
  username                            = local.get_db_username[each.key]
  password                            = local.get_db_password[each.key]
  iam_database_authentication_enabled = each.value.iam_database_authentication_enabled
  storage_type                        = each.value.storage_type
  vpc_id                              = module.ecom-dev-vpc.vpc_id
  vpc_cidr                            = module.ecom-dev-vpc.vpc_cidr_blocks
  db_subnet_group_ids                 = local.db_subnet_ids
  parameter_group_family              = each.value.parameter_group_family
  db_parameters                       = each.value.db_parameters
  multi_az                            = each.value.multi_az
  backup_retention_period             = each.value.backup_retention_period
  kms_key_id                          = each.value.kms_key_id
  auto_minor_version_upgrade          = each.value.auto_minor_version_upgrade
  allow_major_version_upgrade         = each.value.allow_major_version_upgrade
  rds_monitoring_role_name            = each.value.rds_monitoring_role_name
  apply_immediately                   = each.value.apply_immediately
  rds_publicly_accessible             = var.rds_publicly_accessible

  depends_on = [module.ecom-dev-vpc, module.secret_manager, data.aws_subnet.db_subnets_list]
}