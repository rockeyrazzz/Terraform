variable "cluster_name" {
  type        = string
  description = "Name of the EKS cluster"
}

variable "region" {
  type        = string
  description = "Name of the Region"
}

variable "vpc_id" {
  description = "Enter the vpc id"
  type        = string
}

variable "eks_private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs to deploy the cluster into"
}

variable "endpoint_private_access" {
  type        = bool
  description = "Whether to enable private endpoint access"
  default     = true
}
 
variable "endpoint_public_access" {
  type        = bool
  description = "Whether to enable private endpoint access"
  default     = true
}

variable "k8s_version" {
  type        = string
  description = "Kubernetes version for the cluster"
  default     = "1.26"
}

variable "node_group_ami_type" {
  type        = string
  description = "EKS optimized AMI type for SSM parameter path (e.g. amazon-linux-2023/x86_64/standard)"
  default     = "amazon-linux-2023/x86_64/standard"
}

variable "capacity_type" {
  description = "Type of capacity (e.g., ON_DEMAND or SPOT) - deprecated, use capacity_type in node_groups instead"
  type        = string
  default     = ""
}


variable "volume_size" {
  description = "Root EBS disk size (GiB) for EKS managed node groups"
  type        = number
  default     = 100
}
variable "node_groups" {
  type = map(object({
    instance_types = list(string)
    desired_size   = number
    min_size       = number
    max_size       = number
    capacity_type  = string
    labels = optional(map(string), {})

    taints = optional(list(object({
      key    = string
      value  = string
      effect = string # NO_SCHEDULE | NO_EXECUTE | PREFER_NO_SCHEDULE
    })), [])
  }))
  description = "Map of node groups configuration including optional taints"

}

variable "admins" {
  description = "List of EKS admin users/roles"
  type = list(object({
    arn      = string
    username = string
  }))
  default = []
}

variable "viewers" {
  description = "List of EKS read-only access users/roles"
  type = list(object({
    arn      = string
    username = string
  }))
  default = []
}

variable "tags" {
  type = map(string)
  default = {}
}
variable "enable_alb_controller" {
  type    = bool
  default = true
}
variable "enable_external_secrets" {
  description = "Install External Secrets via Helm"
  type        = bool
  default     = false
}

variable "enable_storage_class_gp3" {
  description = "Create gp3 StorageClass"
  type        = bool
  default     = true
}
variable "storage_class_name" {
  description = "Name of the gp3 StorageClass"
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
variable "coredns_addon_version" {
  type    = string
  default = null
}

variable "vpc_cni_addon_version" {
  type    = string
  default = null
}

variable "ebs_csi_addon_version" {
  type    = string
  default = null
}