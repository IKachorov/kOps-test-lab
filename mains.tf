data "aws_s3_bucket" "kops_state" {
  bucket = var.kops_state_bucket_name
}

resource "null_resource" "rendered_dir" {
  provisioner "local-exec" {
    interpreter = ["bash", "-c"]
    command     = "mkdir -p '${path.module}/rendered'"
  }
}

resource "local_file" "cluster_yaml" {
  depends_on = [null_resource.rendered_dir]

  content = templatefile("${path.module}/templates/cluster.yaml.tpl", {
    cluster_name           = var.cluster_name
    kops_state_bucket_name = var.kops_state_bucket_name
    kubernetes_version     = var.kubernetes_version
    availability_zones     = var.availability_zones
  })
  filename = "${path.module}/rendered/cluster.yaml"
}

resource "local_file" "ig_control_plane_yaml" {
  depends_on = [null_resource.rendered_dir]

  content = templatefile("${path.module}/templates/ig-control-plane.yaml.tpl", {
    cluster_name                = var.cluster_name
    availability_zones          = var.availability_zones
    control_plane_instance_type = var.control_plane_instance_type
  })
  filename = "${path.module}/rendered/ig-control-plane.yaml"
}

resource "local_file" "ig_nodes_yaml" {
  depends_on = [null_resource.rendered_dir]

  content = templatefile("${path.module}/templates/ig-nodes.yaml.tpl", {
    cluster_name       = var.cluster_name
    availability_zones = var.availability_zones
    node_instance_type = var.node_instance_type
    node_count         = var.node_count
  })
  filename = "${path.module}/rendered/ig-nodes.yaml"
}

resource "null_resource" "kops_apply" {
  count = var.run_kops_apply ? 1 : 0

  depends_on = [
    data.aws_s3_bucket.kops_state,
    local_file.cluster_yaml,
    local_file.ig_control_plane_yaml,
    local_file.ig_nodes_yaml
  ]

  triggers = {
    cluster_name = var.cluster_name
    bucket_name  = var.kops_state_bucket_name
    aws_region   = var.aws_region
    cluster_sha  = sha256(local_file.cluster_yaml.content)
    control_sha  = sha256(local_file.ig_control_plane_yaml.content)
    nodes_sha    = sha256(local_file.ig_nodes_yaml.content)
  }

  provisioner "local-exec" {
    interpreter = ["bash", "-c"]
    command     = "bash '${path.module}/scripts/kops-apply.sh' '${var.cluster_name}' '${var.kops_state_bucket_name}' '${path.module}'"
  }

  provisioner "local-exec" {
    when        = destroy
    interpreter = ["bash", "-c"]
    command     = "bash '${path.module}/scripts/kops-destroy.sh' '${self.triggers.cluster_name}' '${self.triggers.bucket_name}'"
  }
}