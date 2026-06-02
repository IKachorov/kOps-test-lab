apiVersion: kops.k8s.io/v1alpha2
kind: InstanceGroup
metadata:
  name: control-plane-${availability_zones[0]}
  labels:
    kops.k8s.io/cluster: ${cluster_name}
spec:
  role: ControlPlane
  machineType: ${control_plane_instance_type}
  minSize: 1
  maxSize: 1
  subnets:
  - ${availability_zones[0]}