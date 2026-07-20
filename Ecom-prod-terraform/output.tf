# output "region" {
#   description = "AWS region."
#   value       = var.aws_region
# }

# #VPC
# output "vpc_cidr_block" {
#   value = var.vpc_cidr
# }

# output "vpc_id" {
#   description = "The ID of the VPC"
#   value       = module.vpc.vpc_id
# }

# output "vpc_arn" {
#   description = "The ARN of the VPC"
#   value       = module.vpc.vpc_arn
# }

# output "private_subnets" {
#   description = "List of IDs of private subnets"
#   value       = module.vpc.private_subnets
# }

# output "private_subnet_arns" {
#   description = "List of ARNs of private subnets"
#   value       = module.vpc.private_subnet_arns
# }

# output "public_subnets" {
#   description = "List of IDs of public subnets"
#   value       = module.vpc.public_subnets
# }

# output "public_subnet_arns" {
#   description = "List of ARNs of public subnets"
#   value       = module.vpc.public_subnet_arns
# }

# #EKS
# output "eks_cluster_endpoint" {
#   description = "The endpoint for EKS cluster"
#   value       = module.eks.cluster_endpoint
# }

# output "eks_cluster_name" {
#   description = "The EKS cluster name"
#   value       = module.eks.cluster_name
# }

# output "eks_private_subnet_ids" {
#   description = "The EKS cluster name"
#   value       = module.eks.eks_private_subnet_ids
# }

# # Current EKS component versions (what you are using)
# output "eks_versions" {
#   description = "Current EKS/cluster/addon/chart versions. Use: terraform output eks_versions"
#   value       = module.eks.versions
# }

# # #rds
# # output "all_db_endpoints" {
# #   description = "Endpoints for all RDS instances"
# #   value       = { for k, v in module.rds_instances : k => v.db_endpoint }
# # }

# # output "all_db_ports" {
# #   description = "Ports for all RDS instances"
# #   value       = { for k, v in module.rds_instances : k => v.db_port }
# # }

# # # Access specific database if needed
# # output "dev-shared-services-db_endpoint" {
# #   description = "Dev Shared Services database endpoint"
# #   value       = module.rds_instances["dev-shared-services"].db_endpoint
# # }