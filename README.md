# k8s-devops-lab

> **Complete DevOps Training Lab** — Provision infrastructure with Terraform, configure Kubernetes with Ansible, deploy applications with kubectl.

## The DevOps Pipeline

```
[ Terraform ]  →  [ Ansible ]  →  [ kubectl ]
  Provision         Configure        Deploy
  EC2 nodes         K8s cluster      Application
```

## What's Inside

```
k8s-devops-lab/
├── terraform/          # Provision AWS EC2 nodes, VPC, Security Groups
├── ansible/            # Configure K8s cluster using kubeadm
├── manifests/          # Kubernetes Deployment & Service YAMLs
└── docs/               # Step-by-step setup guides
```

## Modules Covered

| Module | Topic |
|--------|-------|
| M1 | Kubernetes locally with Minikube + VirtualBox |
| M2 | Kubernetes on AWS EC2 with kubeadm (manual) |
| M3 | Cloud-native K8s — EKS (AWS) + AKS (Azure) |
| M4 | Full DevOps pipeline — Terraform + Ansible + K8s |

## Training Website
Full interactive training site: **https://kubernetes-training-pro.netlify.app**

---
*Maintained by Anuj Pal — DevOps Trainer*
