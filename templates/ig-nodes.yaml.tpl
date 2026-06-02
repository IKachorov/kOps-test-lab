apiVersion: kops.k8s.io/v1alpha2
kind: InstanceGroup
metadata:
  name: nodes
  labels:
    kops.k8s.io/cluster: ${cluster_name}
spec:
  role: Node
  machineType: ${node_instance_type}
  minSize: ${node_count}
  maxSize: ${node_count}
  subnets:
%{ for az in availability_zones ~}
  - ${az}
%{ endfor ~}