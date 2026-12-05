# ============================================================
# outputs.tf — Export IPs for Ansible inventory generation
# Run: terraform output -json > ../ansible/tf_output.json
# Note: RHEL 9 default SSH user is ec2-user (not ubuntu)
# ============================================================

output "master_public_ip" {
  description = "Public IP of the K8s master node"
  value       = aws_instance.k8s_master.public_ip
}

output "master_private_ip" {
  description = "Private IP of the K8s master node"
  value       = aws_instance.k8s_master.private_ip
}

output "worker_public_ips" {
  description = "Public IPs of all worker nodes"
  value       = aws_instance.k8s_workers[*].public_ip
}

output "worker_private_ips" {
  description = "Private IPs of all worker nodes"
  value       = aws_instance.k8s_workers[*].private_ip
}

output "ssh_command_master" {
  description = "SSH command to connect to master node (RHEL 9 uses ec2-user)"
  value       = "ssh -i ~/.ssh/k8s-lab.pem ec2-user@${aws_instance.k8s_master.public_ip}"
}
