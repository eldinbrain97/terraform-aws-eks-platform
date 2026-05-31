variable "cluster_name" {
  type        = string
  description = "Name of the EKS cluster."
}

variable "cluster_version" {
  type        = string
  description = "Kubernetes version."
  default     = "1.29"
}

variable "cluster_role_arn" {
  type        = string
  description = "IAM role ARN for the EKS control plane."
}

variable "node_role_arn" {
  type        = string
  description = "IAM role ARN for the node group."
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs where worker nodes run."
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "Public subnet IDs (for the control plane ENIs / ALB)."
}

variable "node_instance_type" {
  type        = string
  description = "EC2 instance type for worker nodes."
  default     = "t3.medium"
}

variable "node_desired" {
  type        = number
  default     = 2
}

variable "node_min" {
  type        = number
  default     = 1
}

variable "node_max" {
  type        = number
  default     = 4
}

variable "tags" {
  type    = map(string)
  default = {}
}
