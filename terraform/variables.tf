# ============================================================
# variables.tf — All configurable inputs
# Region: ap-south-1 (Mumbai)
# Note: vpc_cidr and subnet_cidr removed — using existing
#       default VPC (172.31.0.0/16) instead of creating one.
# ============================================================

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-south-1"
}

variable "my_ip_cidr" {
  description = "CIDR of your control machine's subnet — allows SSH and K8s API access. Use 172.31.0.0/20 when running from devops-training-server, or YOUR_IP/32 from laptop."
  type        = string
  default     = "172.31.0.0/20"
}

variable "key_name" {
  description = "Name for the AWS key pair"
  type        = string
  default     = "k8s-lab-key"
}

variable "public_key_path" {
  description = "Path to your SSH public key file"
  type        = string
  default     = "~/.ssh/k8s-lab.pem.pub"
}

variable "master_instance_type" {
  description = "EC2 instance type for the K8s master node (minimum t3.medium for K8s)"
  type        = string
  default     = "t3.medium"
}

variable "worker_instance_type" {
  description = "EC2 instance type for K8s worker nodes"
  type        = string
  default     = "t3.medium"
}

variable "worker_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 2
}
