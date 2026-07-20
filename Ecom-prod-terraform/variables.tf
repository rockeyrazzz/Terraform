variable "aws_region" {
  description = "description"
}

variable "aws_env" {
  description = "Environment"
  type        = string
}

# variable "account_ids" {
#   description = "Additional AWS account numbers to add to the aws-auth configmap."
#   type        = list(string)
# }


#-----VPC-----
variable "vpc_name" {
  description = "Name of vpc"
  type        = string
}

variable "vpc_cidr" {
  description = "Enter the vpc cidr range"
  type        = string
}

variable "private_subnets_cidr" {
  description = "Enter the private subnets cidr range"
  type        = list(string)
}

variable "public_subnets_cidr" {
  description = "Enter the public subnets cidr range"
  type        = list(string)
}

#-----Secret Manager-----
variable "rds_secret_name" {
  description = "Name of AWS Secrets Manager secret containing DB credentials"
  type        = string
}

variable "rds_secret_recovery_window_in_days" {
  description = "Days before permanent deletion"
  type        = number
  default     = 7
}

#-----RDS-----
variable "db_subnet_names" {
  description = "List of database subnet names (will be looked up dynamically)"
  type        = list(string)
}

variable "rds_databases" {
  description = "Map of RDS database configurations"
  type = map(object({
    environment                         = string
    snapshot_identifier                 = string
    engine                              = string
    instance_class                      = string
    engine_version                      = string
    allocated_storage                   = number
    db_name                             = string
    username                            = string
    password                            = string
    iam_database_authentication_enabled = bool
    storage_type                        = string
    db_subnet_names                     = optional(list(string), [])
    parameter_group_family              = string
    db_parameters                       = list(object({
      name         = string
      value        = string
      apply_method = optional(string, "immediate")
    }))
    multi_az                            = bool
    backup_retention_period             = number
    kms_key_id                          = string
    auto_minor_version_upgrade          = bool
    allow_major_version_upgrade         = bool
    rds_monitoring_role_name            = optional(string)
    apply_immediately                   = bool
    tags                                = map(string)
  }))
}

variable "rds_publicly_accessible" {
  
}


#-----ECR-----

variable "ecr_repositories" {
  description = "List of ECR repositories to create"
  type        = list(string)
}

variable "tags" {
  description = "Tags for ECR resources"
  type        = map(string)
  default     = {}
}

#-----EKS-----
variable "cluster_name" {
  description = "EKS Cluster Name"
  type        = string
}

variable "app_subnet_names" {
  description = "List of application subnet names (will be looked up dynamically)"
  type        = list(string)
}

variable "endpoint_private_access" {
  type        = bool
  description = "Enable private endpoint access for EKS API"
}

variable "endpoint_public_access" {
  type        = bool
  description = "Enable public endpoint access for EKS API"
}

variable "k8s_version" {
  description = "Kubernetes version supported by EKS"
  type        = number
}

variable "node_group_ami_type" {
  description = "EKS optimized AMI type for SSM path (e.g. amazon-linux-2023/x86_64/standard). Versions come from data."
  type        = string
  default     = "amazon-linux-2023/x86_64/standard"
}

variable "node_groups" {
  type = map(object({
    instance_types = list(string)
    desired_size   = number
    max_size       = number
    min_size       = number
    capacity_type  = string
    volume_size    = number
    labels         = optional(map(string), {})
    taints         = list(object({
      key    = string
      value  = string
      effect = string
    })) 
  }))
  description = "Node group configuration map"
}

variable "eks_admins" {
  description = "List of EKS admin users"
  type = list(object({
    arn      = string
    username = string
  }))
  default = []
}

variable "eks_viewers" {
  description = "List of EKS read-only access users"
  type = list(object({
    arn      = string
    username = string
  }))
  default = []
}

# variable "capacity_type" {
#   description = "Type of capacity (e.g., ON_DEMAND or SPOT)"
#   type        = string
# }

variable "volume_size" {
  description = "EBS volume size for the root device in the EC2NodeClass (e.g., '30Gi')"
  type        = string
  default     = "100Gi"  # Default value; override when calling the module
}

variable "storage_class_name" {
  description = "Name for the Kubernetes StorageClass to be created (e.g., 'gp3')"
  type        = string
  default     = "gp3"
}
variable "kube_proxy_addon_version" {
  description = "EKS kube-proxy addon version"
  type        = string
  default     = null
}
variable "eks_node_release_version" {
  description = "EKS managed node group AMI release version"
  type        = string
  default     = null
}