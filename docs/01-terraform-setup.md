# Terraform Setup Guide

## Install Terraform

### macOS
```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
terraform version
```

### Ubuntu/Debian
```bash
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform
```

### Windows (Chocolatey)
```powershell
choco install terraform
```

## Configure AWS Credentials
```bash
aws configure
# AWS Access Key ID: <your-key>
# AWS Secret Access Key: <your-secret>
# Default region: us-east-1
```

## Generate SSH Key Pair
```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/k8s-lab.pem -N ""
```

## Run Terraform
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — set my_ip_cidr
terraform init
terraform plan
terraform apply
# When done:
terraform destroy
```
