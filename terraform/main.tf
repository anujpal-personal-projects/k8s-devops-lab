# ============================================================
# main.tf — Provision K8s cluster nodes on AWS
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
# Data: latest Ubuntu 22.04 LTS AMI
# ------------------------------------------------------------
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ------------------------------------------------------------
# VPC & Networking
# ------------------------------------------------------------
resource "aws_vpc" "k8s" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = { Name = "k8s-lab-vpc", ManagedBy = "terraform" }
}

resource "aws_internet_gateway" "k8s" {
  vpc_id = aws_vpc.k8s.id
  tags   = { Name = "k8s-lab-igw" }
}

resource "aws_subnet" "k8s_public" {
  vpc_id                  = aws_vpc.k8s.id
  cidr_block              = var.subnet_cidr
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true
  tags = { Name = "k8s-lab-public-subnet" }
}

resource "aws_route_table" "k8s" {
  vpc_id = aws_vpc.k8s.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.k8s.id
  }
  tags = { Name = "k8s-lab-rt" }
}

resource "aws_route_table_association" "k8s" {
  subnet_id      = aws_subnet.k8s_public.id
  route_table_id = aws_route_table.k8s.id
}

# ------------------------------------------------------------
# Security Group — K8s required ports
# ------------------------------------------------------------
resource "aws_security_group" "k8s" {
  name        = "k8s-cluster-sg"
  description = "Security group for Kubernetes cluster nodes"
  vpc_id      = aws_vpc.k8s.id

  ingress {
    description = "SSH"
    from_port   = 22; to_port = 22; protocol = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }
  ingress {
    description = "K8s API server"
    from_port   = 6443; to_port = 6443; protocol = "tcp"
    cidr_blocks = [var.my_ip_cidr, var.vpc_cidr]
  }
  ingress {
    description = "etcd"
    from_port   = 2379; to_port = 2380; protocol = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }
  ingress {
    description = "kubelet"
    from_port   = 10250; to_port = 10255; protocol = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }
  ingress {
    description = "Flannel VXLAN"
    from_port   = 8472; to_port = 8472; protocol = "udp"
    cidr_blocks = [var.vpc_cidr]
  }
  ingress {
    description = "NodePort services"
    from_port   = 30000; to_port = 32767; protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "All intra-cluster"
    from_port   = 0; to_port = 0; protocol = "-1"
    self        = true
  }
  egress {
    from_port   = 0; to_port = 0; protocol = "-1"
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
# EC2: Master Node
# ------------------------------------------------------------
resource "aws_instance" "k8s_master" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.master_instance_type
  subnet_id              = aws_subnet.k8s_public.id
  vpc_security_group_ids = [aws_security_group.k8s.id]
  key_name               = aws_key_pair.k8s_lab.key_name

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "k8s-master"; Role = "master"
    ManagedBy = "terraform"; Project = "k8s-devops-lab"
  }
}

# ------------------------------------------------------------
# EC2: Worker Nodes
# ------------------------------------------------------------
resource "aws_instance" "k8s_workers" {
  count                  = var.worker_count
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.worker_instance_type
  subnet_id              = aws_subnet.k8s_public.id
  vpc_security_group_ids = [aws_security_group.k8s.id]
  key_name               = aws_key_pair.k8s_lab.key_name

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "k8s-worker-${count.index + 1}"; Role = "worker"
    ManagedBy = "terraform"; Project = "k8s-devops-lab"
  }
}
