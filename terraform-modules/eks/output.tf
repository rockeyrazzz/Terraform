output "cluster_endpoint" {
  value       = aws_eks_cluster.this.endpoint
  description = "EKS cluster API server endpoint"
}

output "cluster_name" {
  value       = aws_eks_cluster.this.name
  description = "EKS cluster name"
}

output "cluster_security_group_id" {
  value       = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  description = "Security group used by the EKS control plane"
}

output "node_group_names" {
  value = [for ng in aws_eks_node_group.this : ng.node_group_name]
}

output "node_group_arns" {
  value = [for ng in aws_eks_node_group.this : ng.arn]
}


output "cluster_certificate_authority_data" {
  value = aws_eks_cluster.this.certificate_authority[0].data
}

output "oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.eks.arn
}

output "eks_private_subnet_ids" {
  description = "Private subnet IDs used by the EKS cluster"
  value       = var.eks_private_subnet_ids
}

output "versions" {
  description = "Current versions deployed (from data and addons). Use: terraform output versions"
  value = {
    cluster_k8s_version          = aws_eks_cluster.this.version
    node_group_release_version    = local.node_group_release_version
    vpc_cni_addon_version         = aws_eks_addon.vpc_cni.addon_version
    coredns_addon_version         = aws_eks_addon.coredns.addon_version
    kube_proxy_addon_version      = aws_eks_addon.kube_proxy.addon_version
    ebs_csi_addon_version         = aws_eks_addon.ebs_csi.addon_version
    # alb_controller_chart_version   = var.enable_alb_controller ? helm_release.alb_controller[0].version : null
    # external_secrets_chart_version = var.enable_external_secrets ? helm_release.external_secrets[0].version : null
    alb_controller_chart_version   = try(helm_release.alb_controller[0].version, null)
    external_secrets_chart_version = try(helm_release.external_secrets[0].version, null)
  }
}

