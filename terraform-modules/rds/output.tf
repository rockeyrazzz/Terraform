# outputs.tf

output "db_endpoint" {
  description = "The endpoint of the RDS instance"
  value       = aws_db_instance.rds_instance.endpoint
}

output "db_port" {
  description = "The port of the RDS instance"
  value       = local.db_port
}

output "security_group_id" {
  description = "The ID of the created security group"
  value       = aws_security_group.rds_sg.id
}

output "monitoring_role_arn" {
  description = "The ARN of the monitoring IAM role"
  value       = aws_iam_role.rds_monitoring_role.arn
}