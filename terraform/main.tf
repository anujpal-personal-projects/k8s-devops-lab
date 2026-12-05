# ============================================================
# main.tf — Provision K8s cluster nodes on AWS
# Region: ap-south-1 (Mumbai)
# VPC: uses existing default VPC — no new VPC created
# OS: RHEL 9 (Red Hat Enterprise Linux)
# Usage: terraform init && terraform plan && terraform apply
# ============================================================

terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# ------------------------------------------------------------
# Data: Latest RHEL 9 AMI (Red Hat official)
# ------------------------------------------------------------
data "aws_ami" "rhel9" {
  most_recent = true
  owners      = ["309956199498"] # Red Hat Inc

  filter {
    name   = "name"
    values = ["RHEL-9.*_HVM-*-x86_64-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# ------------------------------------------------------------
# Data: Existing Default VPC (172.31.0.0/16)
# No new VPC created — reuse the existing default VPC
# so that the control machine (devops-training-server) can
# reach the K8s nodes via private IP without any VPC peering.
# ------------------------------------------------------------
data "aws_vpc" "default" {
  default = true
}

data "aws_subnet" "default" {
  vpc_id            = data.aws_vpc.default.id
  availability_zone = "${var.aws_region}a"
  default_for_az    = true
}

# ------------------------------------------------------------
# Security Group — K8s required ports
# ------------------------------------------------------------
resource "aws_security_group" "k8s" {
  name        = "k8s-cluster-sg"
  description = "Security group for Kubernetes cluster nodes"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH from control machine subnet (172.31.0.0/20)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }
  ingress {
    description = "K8s API server"
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }
  ingress {
    description = "etcd"
    from_port   = 2379
    to_port     = 2380
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.default.cidr_block]
  }
  ingress {
    description = "kubelet API"
    from_port   = 10250
    to_port     = 10255
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.default.cidr_block]
  }
  ingress {
    description = "Flannel VXLAN"
    from_port   = 8472
    to_port     = 8472
    protocol    = "udp"
    cidr_blocks = [data.aws_vpc.default.cidr_block]
  }
  ingress {
    description = "NodePort services"
    from_port   = 30000
    to_port     = 32767
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "All intra-cluster traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "k8s-lab-sg", ManagedBy = "terraform" }
}

# ------------------------------------------------------------
# SSH Key Pair
# ------------------------------------------------------------
resource "aws_key_pair" "k8s_lab" {
  key_name   = var.key_name
  public_key = file(var.public_key_path)
}

# ------------------------------------------------------------
# EC2: Master Node (RHEL 9, t3.medium)
# ------------------------------------------------------------
resource "aws_instance" "k8s_master" {
  ami                    = data.aws_ami.rhel9.id
  instance_type          = var.master_instance_type
  subnet_id              = data.aws_subnet.default.id
  vpc_security_group_ids = [aws_security_group.k8s.id]
  key_name               = aws_key_pair.k8s_lab.key_name

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name      = "k8s-master"
    Role      = "master"
    OS        = "RHEL-9"
    ManagedBy = "terraform"
    Project   = "k8s-devops-lab"
  }
}

# ------------------------------------------------------------
# EC2: Worker Nodes (RHEL 9, t3.medium)
# ------------------------------------------------------------
resource "aws_instance" "k8s_workers" {
  count                  = var.worker_count
  ami                    = data.aws_ami.rhel9.id
  instance_type          = var.worker_instance_type
  subnet_id              = data.aws_subnet.default.id
  vpc_security_group_ids = [aws_security_group.k8s.id]
  key_name               = aws_key_pair.k8s_lab.key_name

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name      = "k8s-worker-${count.index + 1}"
    Role      = "worker"
    OS        = "RHEL-9"
    ManagedBy = "terraform"
    Project   = "k8s-devops-lab"
  }
}
