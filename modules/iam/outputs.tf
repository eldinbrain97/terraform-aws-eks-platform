output "cluster_role_arn" {
  value       = aws_iam_role.cluster.arn
  description = "ARN of the EKS cluster IAM role."
}

output "node_role_arn" {
  value       = aws_iam_role.node.arn
  description = "ARN of the EKS node group IAM role."
}
