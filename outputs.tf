output "cluster_name" {
  value = var.cluster_name
}

output "dns_zone" {
  value = var.dns_zone
}


output "kops_state_store" {
  value = "s3://${data.aws_s3_bucket.kops_state.bucket}"
}

output "kubeconfig_export_command" {
  value = "export KOPS_STATE_STORE=s3://${data.aws_s3_bucket.kops_state.bucket} && kops export kubeconfig --name ${var.cluster_name} --admin"
}

output "kubectl_test_command" {
  value = "kubectl get nodes -o wide"
}