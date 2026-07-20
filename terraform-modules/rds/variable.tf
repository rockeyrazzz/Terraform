variable "environment" {
  description = "Environment"
  type        = string
}

variable "tags" {
  description = "Tags for ECR resources"
  type        = map(string)
  default     = {}
}

variable "snapshot_identifier" {
  description = "Snapshot identifier to restore the DB from"
  type        = string
  default     = null
}

variable "identifier" {
  description = "Name of the RDS instance"
  type        = string
  default     = null
}

variable "engine" {
  description = "The database engine type (e.g., mysql, postgres)"
  type        = string
}

variable "instance_class" {
  description = "The RDS instance class (e.g., db.t3.micro)"
  type        = string
}

variable "engine_version" {
  description = "The version of the database engine (e.g., 8.0 for MySQL, 13 for PostgreSQL)"
  type        = string
}

variable "allocated_storage" {
  description = "The allocated storage in GB"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "The name of the database"
  type        = string
}

variable "username" {
  description = "The master username for the database"
  type        = string
}

variable "password" {
  description = "The master password for the database"
  type        = string
  sensitive   = true
}

variable "iam_database_authentication_enabled" {
  description = "Enable IAM DB authentication"
  type        = bool
  default     = false
}

variable "storage_type" {
  description = "The storage type (e.g., gp2, io1)"
  type        = string
  default     = "gp3"
}

variable "db_subnet_group_ids" {
  description = "List of subnet IDs for the DB subnet group"
  type        = list(string)
}

variable "parameter_group_family" {
  description = "DB parameter group family (e.g. postgres16, mysql8.0)"
  type        = string
}

variable "db_parameters" {
  description = "List of DB parameters for RDS parameter group"
  type = list(object({
    name         = string
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = []
}

variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "The CIDR block of the VPC to allow traffic from"
  type        = string
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Days to retain backups for"
  type        = number
  default     = 7
}

variable "kms_key_id" {
  description = "KMS key to encrypt the RDS"
  type        = string
  default     = null
}

variable "auto_minor_version_upgrade" {
  description = "Minor engine upgrades will be applied automatically or not"
  type        = bool
  default     = false
}

variable "allow_major_version_upgrade" {
  description = "Major version upgrades are allowed or not"
  type        = bool
  default     = false
}

variable "rds_monitoring_role_name" {
  description = "Optional custom name for RDS monitoring IAM role"
  type        = string
  default     = null
}

variable "apply_immediately" {
  description = "Apply chnages immediately"
  type        = bool
  default     = false
}

variable "rds_publicly_accessible" {
  description = "Whether the RDS instance is publicly accessible"
  type        = bool
  default     = false
}