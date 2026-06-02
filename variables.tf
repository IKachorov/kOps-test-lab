variable "aws_region" {
  description = "AWS region for the lab."
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  description = "Full DNS name of the kOps cluster."
  type        = string
  default     = "k8s.lab.ik-projects.xyz"
}

variable "dns_zone" {
  description = "Delegated Route53 hosted zone for the lab."
  type        = string
  default     = "lab.ik-projects.xyz"
}

variable "kops_state_bucket_name" {
  description = "Globally unique S3 bucket name for kOps state."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for kOps."
  type        = string
  default     = "1.29.0"
}

variable "control_plane_instance_type" {
  description = "EC2 instance type for the control plane."
  type        = string
  default     = "t3.small"
}

variable "node_instance_type" {
  description = "EC2 instance type for worker nodes."
  type        = string
  default     = "t3.small"
}

variable "node_count" {
  description = "Number of worker nodes."
  type        = number
  default     = 1
}

variable "availability_zones" {
  description = "AZs to use."
  type        = list(string)
  default     = ["us-east-1a"]
}

variable "run_kops_apply" {
  description = "Whether Terraform should execute kOps apply automatically."
  type        = bool
  default     = false
}