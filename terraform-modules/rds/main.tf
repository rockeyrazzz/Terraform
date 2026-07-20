# main.tf

locals {
  db_ports = {
    mysql    = 3306
    postgres = 5432
  }
  db_port = lookup(local.db_ports, var.engine, null)
}

resource "aws_security_group" "rds_sg" {
  name        = "rds-sg-${var.identifier}"
  description = "Security group for RDS instance allowing VPC traffic only"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = local.db_port
    to_port     = local.db_port
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    ignore_changes = [
      ingress,
      egress
    ]
  }

  tags = {
    Name = "rds-sg-${var.identifier}"
  }
}

resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "rds-subnet-group-${var.identifier}"
  subnet_ids = var.db_subnet_group_ids

  tags = {
    Name = "rds-subnet-group-${var.identifier}"
  }
}

resource "aws_iam_role" "rds_monitoring_role" {
  name = coalesce(var.rds_monitoring_role_name, "rds-monitoring-role-${var.identifier}")

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "rds_monitoring_attachment" {
  role       = aws_iam_role.rds_monitoring_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_db_parameter_group" "rds_parameter_group" {
  name   = "rds-pg-${var.identifier}"
  family = var.parameter_group_family

  dynamic "parameter" {
    for_each = var.db_parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = lookup(parameter.value, "apply_method", "immediate")
    }
  }

  tags = {
    Name = "rds-pg-${var.identifier}"
  }
}

resource "aws_db_instance" "rds_instance" {
  snapshot_identifier                 = var.snapshot_identifier
  identifier                          = var.identifier
  engine                              = var.engine
  instance_class                      = var.instance_class
  engine_version                      = var.engine_version
  allocated_storage                   = var.allocated_storage
  db_name                             = var.snapshot_identifier == null ? var.db_name : null
  username                            = var.snapshot_identifier == null ? var.username : null
  password                            = var.password
  iam_database_authentication_enabled = var.iam_database_authentication_enabled
  storage_type                        = var.storage_type
  db_subnet_group_name                = aws_db_subnet_group.rds_subnet_group.name
  parameter_group_name                = aws_db_parameter_group.rds_parameter_group.name
  vpc_security_group_ids              = [aws_security_group.rds_sg.id]
  multi_az                            = var.multi_az
  backup_retention_period             = var.backup_retention_period
  monitoring_interval                 = 60
  monitoring_role_arn                 = aws_iam_role.rds_monitoring_role.arn
  storage_encrypted                   = true
  kms_key_id                          = var.snapshot_identifier == null ? var.kms_key_id : null
  publicly_accessible                 = var.rds_publicly_accessible
  performance_insights_enabled        = true
  skip_final_snapshot                 = true
  deletion_protection                 = true
  auto_minor_version_upgrade          = var.auto_minor_version_upgrade
  allow_major_version_upgrade         = var.allow_major_version_upgrade
  apply_immediately                   = var.apply_immediately

  tags                                = merge(var.tags, { Environment = var.environment})

  depends_on                          = [aws_iam_role_policy_attachment.rds_monitoring_attachment]
}