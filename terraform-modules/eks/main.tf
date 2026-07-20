# IAM Role for the EKS Cluster
resource "aws_iam_role" "eks_cluster_role" {
  name = "${var.cluster_name}-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        # Federated = "arn:aws:iam::442579209352:oidc-provider/oidc.eks.ap-south-1.amazonaws.com/id/2761E1AC39A40FCD6337DEA8A64E6F73"
        Service = "eks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
      # Condition = {
      #   StringEquals = {
      #       "oidc.eks.ap-south-1.amazonaws.com/id/2761E1AC39A40FCD6337DEA8A64E6F73:sub" = "system:serviceaccount:kube-system:cluster-autoscaler"
      #   }
      # }
    }]
  })

  tags = var.tags
}

# Attach required managed policies for EKS cluster
resource "aws_iam_role_policy_attachment" "eks_cluster_AmazonEKSClusterPolicy" {
  role       = aws_iam_role.eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role_policy_attachment" "eks_cluster_AmazonEKSServicePolicy" {
  role       = aws_iam_role.eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSServicePolicy"
}

##################
# IAM Role For NodeGroup
resource "aws_iam_role" "eks_node_group_role" {
  name = "${var.cluster_name}-node-group-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = var.tags
}

# Attach standard managed policies for nodes
resource "aws_iam_role_policy_attachment" "AmazonEKSWorkerNodePolicy" {
  role       = aws_iam_role.eks_node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "AmazonEC2ContainerRegistryReadOnly" {
  role       = aws_iam_role.eks_node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "AmazonEKS_CNI_Policy" {
  role       = aws_iam_role.eks_node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "AmazonSSMManagedInstanceCore" {
  role       = aws_iam_role.eks_node_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

##################
# EKS Cluster
resource "aws_eks_cluster" "this" {
  name     = var.cluster_name
  role_arn = aws_iam_role.eks_cluster_role.arn

  vpc_config {
    subnet_ids              = var.eks_private_subnet_ids
    endpoint_private_access = var.endpoint_private_access
    endpoint_public_access  = var.endpoint_public_access 
  }

  access_config {
    authentication_mode = "API_AND_CONFIG_MAP"
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_AmazonEKSClusterPolicy,
    aws_iam_role_policy_attachment.eks_cluster_AmazonEKSServicePolicy
  ]

  version = var.k8s_version
  tags    = var.tags
}

resource "aws_eks_access_entry" "admins" {
  for_each = { for a in var.admins : a.arn => a }

  cluster_name  = aws_eks_cluster.this.name
  principal_arn = each.value.arn
  user_name     = each.value.username
  type          = "STANDARD"

  depends_on = [aws_eks_cluster.this]
}

resource "aws_eks_access_policy_association" "admins" {
  for_each = aws_eks_access_entry.admins

  cluster_name  = aws_eks_cluster.this.name
  principal_arn = each.value.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [aws_eks_access_entry.admins]
}

resource "aws_eks_access_entry" "viewers" {
  for_each = { for v in var.viewers : v.arn => v }

  cluster_name  = aws_eks_cluster.this.name
  principal_arn = each.value.arn
  user_name     = each.value.username
  type          = "STANDARD"

  depends_on = [aws_eks_cluster.this]
}

resource "aws_eks_access_policy_association" "viewers" {
  for_each = aws_eks_access_entry.viewers

  cluster_name  = aws_eks_cluster.this.name
  principal_arn = each.value.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [aws_eks_access_entry.viewers]
}

# Allow pods to communicate with the cluster API
resource "aws_security_group_rule" "cluster_ingress_https" {
  description              = "Allow pods to communicate with the cluster API"
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  source_security_group_id = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [description]
  }
}

# Critical: Allow the cluster control plane to communicate with kubelet on nodes
resource "aws_security_group_rule" "cluster_ingress_node_kubelet" {
  description              = "Allow cluster control plane to communicate with kubelet"
  type                     = "ingress"
  from_port                = 10250
  to_port                  = 10250
  protocol                 = "tcp"
  security_group_id        = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  source_security_group_id = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [description]
  }
}

# Allow nodes to access CoreDNS TCP
resource "aws_security_group_rule" "cluster_ingress_dns_tcp" {
  description       = "Allow nodes CoreDNS TCP"
  type              = "ingress"
  from_port         = 53
  to_port           = 53
  protocol          = "tcp"
  security_group_id = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  self              = true

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [description]
  }
}

# Allow nodes to access CoreDNS UDP
resource "aws_security_group_rule" "cluster_ingress_dns_udp" {
  description       = "Allow nodes CoreDNS UDP"
  type              = "ingress"
  from_port         = 53
  to_port           = 53
  protocol          = "udp"
  security_group_id = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  self              = true

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [description]
  }
}

# # Egress rule to allow all outbound traffic
# resource "aws_security_group_rule" "cluster_egress_all" {
#   description       = "Allow all outbound traffic"
#   type              = "egress"
#   from_port         = 0
#   to_port           = 0
#   protocol          = "-1"
#   cidr_blocks       = ["0.0.0.0/0"]
#   security_group_id = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id

#   lifecycle {
#     create_before_destroy = true
#     ignore_changes        = [description]
#   }
# }

# resource "aws_security_group_rule" "cluster_egress_all" {
# }

##################
# Create IAM OIDC provider dynamically
resource "aws_iam_openid_connect_provider" "eks" {
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.oidc.certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.this.identity[0].oidc[0].issuer
  lifecycle {
    ignore_changes = [thumbprint_list]
  }

  depends_on = [aws_eks_cluster.this]
}

##################
# Create Instance Profile for Nodes (needed for Karpenter compatibility)
resource "aws_iam_instance_profile" "eks_node_instance_profile" {
  name = "${var.cluster_name}-eks-node-instance-profile"
  role = aws_iam_role.eks_node_group_role.name
}

##################
# Managed node groups (version + release_version per EKS node group docs)
resource "aws_eks_node_group" "this" {
  for_each = var.node_groups

  cluster_name    = aws_eks_cluster.this.name
  node_group_name = each.key
  version         = aws_eks_cluster.this.version
  release_version = var.eks_node_release_version
  node_role_arn   = aws_iam_role.eks_node_group_role.arn
  subnet_ids      = var.eks_private_subnet_ids
  capacity_type   = each.value.capacity_type
  disk_size       = var.volume_size
  ami_type        = var.node_group_ami_type

  scaling_config {
    desired_size = each.value.desired_size
    max_size     = each.value.max_size
    min_size     = each.value.min_size
  }

  update_config {
    max_unavailable = 1
  }
  labels = each.value.labels

  dynamic "taint" {
    for_each = each.value.taints
    content {
      key    = taint.value.key
      value  = taint.value.value
      effect = taint.value.effect
    }
  }

  # Wait for security group rules to be created
  depends_on = [
    aws_iam_role_policy_attachment.AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.AmazonEC2ContainerRegistryReadOnly,
    aws_iam_role_policy_attachment.AmazonEKS_CNI_Policy,
    aws_security_group_rule.cluster_ingress_https,
    aws_security_group_rule.cluster_ingress_node_kubelet,
  ]

  instance_types = each.value.instance_types
  tags          = merge(var.tags, { "Name" = "${var.cluster_name}-${each.key}" })
  
  lifecycle {
    create_before_destroy = false
  }
}

##################
# EKS-optimized AMI release_version for node group (SSM sub-parameter)
# data "aws_ssm_parameter" "eks_ami_release_version" {
#   name = "/aws/service/eks/optimized-ami/${aws_eks_cluster.this.version}/${var.node_group_ami_type}/recommended/release_version"
# }


# data "aws_ssm_parameter" "eks_ami_release_version" {
#   # Change the segment 'AL2023_ARM_64_STANDARD' to 'amazon-linux-2023/arm64/standard'
#   name = "/aws/service/eks/optimized-ami/1.34/amazon-linux-2023/arm64/standard/recommended/release_version"
# }


data "aws_ssm_parameter" "eks_ami_release_version" {
  # Map 'AL2023_ARM_64_STANDARD' to 'amazon-linux-2023/arm64/standard'
  name = "/aws/service/eks/optimized-ami/1.34/amazon-linux-2023/x86_64/standard/recommended/release_version"
}

# "/aws/service/eks/optimized-ami/1.34/amazon-linux-2023/arm64/standard/recommended/release_version"


locals {
  node_group_release_version = nonsensitive(data.aws_ssm_parameter.eks_ami_release_version.value)
}

##################
# Get OIDC issuer URL from cluster
data "tls_certificate" "oidc" {
  url        = aws_eks_cluster.this.identity[0].oidc[0].issuer
  depends_on = [aws_eks_cluster.this]
}