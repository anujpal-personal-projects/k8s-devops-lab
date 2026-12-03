# Ansible Setup Guide

## Install Ansible

### macOS
```bash
brew install ansible
```

### Ubuntu/Debian
```bash
sudo apt update
sudo add-apt-repository --yes --update ppa:ansible/ansible
sudo apt install ansible
```

### pip
```bash
pip3 install ansible
```

## Install Required Collections
```bash
ansible-galaxy collection install community.general
ansible-galaxy collection install ansible.posix
```

## Generate Ansible Inventory
```bash
cd terraform
terraform output -json > ../ansible/tf_output.json
cd ../ansible
python3 gen_inventory.py
cat inventory.ini
```

## Test Connectivity
```bash
ansible all -i inventory.ini -m ping
```

## Run Full Setup
```bash
# Option A: Step by step (recommended for learning)
ansible-playbook -i inventory.ini k8s-prereqs.yml
ansible-playbook -i inventory.ini k8s-init.yml
ansible-playbook -i inventory.ini k8s-join.yml

# Option B: Everything at once
ansible-playbook -i inventory.ini site.yml
```
