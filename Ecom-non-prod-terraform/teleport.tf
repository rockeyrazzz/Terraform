# resource "aws_security_group" "eu_prod_teleport_sg" {
#   name        = "eu-prod-teleport"
#   description = "Security group for eu-prod-teleport EC2 instance"
#   vpc_id      = module.vpc.vpc_id

#   ingress {
#     from_port   = 443
#     to_port     = 443
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   lifecycle {
#     # Prevent drift from external manual changes
#     ignore_changes = [
#       tags["ManagedBy"],
#     ]
#   }

#   tags = {
#     Name = "eu-prod-teleport"
#   }
# }

# resource "aws_instance" "eu_prod_teleport" {
#   ami           = var.teleport_ami_id
#   instance_type = var.teleport_instance_type
#   subnet_id     = var.teleport_subnet_id
#   iam_instance_profile = aws_iam_instance_profile.eu_prod_teleport_profile.name
#   vpc_security_group_ids = [aws_security_group.eu_prod_teleport_sg.id]
#   associate_public_ip_address = var.teleport_associate_public_ip

#   tags = {
#     Name = "eu-prod-teleport"
#   }
# }

# resource "aws_eip" "eu_prod_teleport_eip" {
#   domain = "vpc"

#   tags = {
#     Name = "eu-prod-teleport"
#   }
# }

# resource "aws_eip_association" "eu_prod_teleport_eip_assoc" {
#   instance_id = aws_instance.eu_prod_teleport.id
#   allocation_id = aws_eip.eu_prod_teleport_eip.id
# }

# ##DynamoDB Table for Teleport Cluster State
# resource "aws_dynamodb_table" "eu_prod_teleport_cluster_state" {
#   name           = var.teleport_table_name
#   billing_mode   = var.teleport_billing_mode
#   stream_enabled = var.stream_enabled
#   stream_view_type = "NEW_IMAGE"
#   hash_key       = "HashKey"
#   range_key      = "FullPath"

#   attribute {
#     name = "HashKey"
#     type = "S"
#   }

#   attribute {
#     name = "FullPath"
#     type = "S"
#   }

#   tags = {
#     Name        = "teleport-cluster-state"
#     ManagedBy   = "Terraform"
#   }
# }


# ##S3 Bucket for Teleport Session Recording
# resource "aws_s3_bucket" "eu_prod_teleport_session_storage_bucket" {
#   bucket = "eu-prod-teleport-session-storage-bucket"

#   tags = {
#     Name        = "eu-prod-teleport-session-storage-bucket"
#     ManagedBy   = "terraform"
#   }
# }

# resource "aws_s3_bucket_versioning" "eu_prod_teleport_session_storage_bucket_versioning" {
#   bucket = aws_s3_bucket.eu_prod_teleport_session_storage_bucket.id

#   versioning_configuration {
#     status = "Enabled"
#   }
# }

# resource "aws_s3_bucket_public_access_block" "eu_prod_teleport_session_storage_bucket_public_access_block" {
#   bucket = aws_s3_bucket.eu_prod_teleport_session_storage_bucket.id

#   block_public_acls       = true
#   block_public_policy     = true
#   ignore_public_acls      = true
#   restrict_public_buckets = true
# }




# #IAM ROLE FOR TELEPORT TO ACCESS DYNAMODB AND S3 AND EKS
# resource "aws_iam_role" "eu_prod_teleport_role" {
#   name = "eu-prod-teleport-role"

#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [{
#       Effect = "Allow"
#       Principal = {
#         Service = "ec2.amazonaws.com"
#       }
#       Action = "sts:AssumeRole"
#     }]
#   })
# }

# resource "aws_iam_role_policy_attachment" "eu_prod_teleport_ssm" {
#   role       = aws_iam_role.eu_prod_teleport_role.name
#   policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
# }

# resource "aws_iam_policy" "eu_prod_teleport_policy" {
#   name = "eu-prod-teleport-policy"

#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect = "Allow"
#         Action = [
#           "dynamodb:BatchWriteItem",
#           "dynamodb:UpdateTimeToLive",
#           "dynamodb:PutItem",
#           "dynamodb:DeleteItem",
#           "dynamodb:Scan",
#           "dynamodb:Query",
#           "dynamodb:UpdateItem",
#           "dynamodb:DescribeTimeToLive",
#           "dynamodb:DescribeTable",
#           "dynamodb:GetItem",
#           "dynamodb:DescribeStream",
#           "dynamodb:GetShardIterator",
#           "dynamodb:GetRecords"

#         ]
#         Resource = [
#           aws_dynamodb_table.eu_prod_teleport_cluster_state.arn,
#           "${aws_dynamodb_table.eu_prod_teleport_cluster_state.arn}/stream/*"
#         ]
#       },
#       {
#         Effect = "Allow"
#         Action = [
#           "s3:PutObject",
#           "s3:GetObject",
#           "s3:GetObjectVersion",
#           "s3:ListBucket",
#           "s3:ListBucketVersions",
#           "s3:GetBucketVersioning",
#           "s3:ListBucketMultipartUploads",
#           "s3:AbortMultipartUpload"
#         ]
#         Resource = [
#           "arn:aws:s3:::eu-prod-teleport-session-storage-bucket",
#           "arn:aws:s3:::eu-prod-teleport-session-storage-bucket/*"
#         ]
#       },
#       {
#         Sid    = "RDSConnect"
#         Effect = "Allow"
#         Action = "rds-db:connect"
#         Resource = "*"
#       },

#       {
#         Sid    = "RDSMetadata"
#         Effect = "Allow"
#         Action = [
#           "rds:DescribeDBInstances",
#           "rds:DescribeDBClusters"
#         ]
#         Resource = "*"
#       },
#       {
#         Effect = "Allow"
#         Action = [
#           "eks:DescribeCluster",
#           "eks:ListClusters",
#           "eks:CreateAccessEntry",
#           "eks:DeleteAccessEntry",
#           "eks:DescribeAccessEntry",
#           "eks:ListAccessEntries",
#           "eks:AssociateAccessPolicy",
#           "eks:DisassociateAccessPolicy",
#           "eks:ListAssociatedAccessPolicies"
#         ]
#         Resource = "*"
#       }

#     ]
#   })
# }

# resource "aws_iam_role_policy_attachment" "eu_prod_teleport_custom_attach" {
#   role       = aws_iam_role.eu_prod_teleport_role.name
#   policy_arn = aws_iam_policy.eu_prod_teleport_policy.arn
# }

# resource "aws_iam_instance_profile" "eu_prod_teleport_profile" {
#   name = "eu-prod-teleport-profile"
#   role = aws_iam_role.eu_prod_teleport_role.name
# }
