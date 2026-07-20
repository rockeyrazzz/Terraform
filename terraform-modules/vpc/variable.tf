variable "aws_region" {
  description = "Enter the region code"
  type        = string
}

# variable "account_ids" {
#   description = "Enter the account ids"
#   type        = list(string)
# }

# variable "shared_environment" {
#   description = "tags for shared environment"
# }

# variable "project" {
#   description = "Name of the project"
# }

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

variable "public_subnet_suffix" {
  description = "Suffix to append to public subnets name"
  type        = string
  default     = "public"
}

variable "private_subnet_suffix" {
  description = "Suffix to append to private subnets name"
  type        = string
  default     = "private"
}