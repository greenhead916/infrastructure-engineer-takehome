variable "name" {
  description = "EKS cluster name"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
}

variable "subnet_ids" {
  description = "Subnets for the EKS cluster and node group"
  type        = list(string)
}

variable "instance_types" {
  description = "EC2 instance types for the managed node group"
  type        = list(string)
}

variable "desired_size" {
  type = number
}

variable "min_size" {
  type = number
}

variable "max_size" {
  type = number
}

variable "kms_key_arn" {
  description = "Customer-managed KMS key ARN for EKS encryption"
  type        = string
}