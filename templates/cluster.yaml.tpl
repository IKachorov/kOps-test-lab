apiVersion: kops.k8s.io/v1alpha2
kind: Cluster
metadata:
  name: ${cluster_name}
spec:
  cloudProvider: aws
  configBase: s3://${kops_state_bucket_name}/${cluster_name}
  kubernetesVersion: ${kubernetes_version}
  channel: stable

  networking:
    kubenet: {}

  networkCIDR: 172.20.0.0/16
  nonMasqueradeCIDR: 100.64.0.0/10

  topology:
    controlPlane: public
    nodes: public

  api:
    loadBalancer:
      type: Public
      class: Classic

  authorization:
    rbac: {}

  sshAccess:
  - 0.0.0.0/0

  kubernetesApiAccess:
  - 0.0.0.0/0

  etcdClusters:
  - name: main
    etcdMembers:
%{ for az in availability_zones ~}
    - name: ${az}
      instanceGroup: control-plane-${az}
%{ endfor ~}
  - name: events
    etcdMembers:
%{ for az in availability_zones ~}
    - name: ${az}
      instanceGroup: control-plane-${az}
%{ endfor ~}

  subnets:
%{ for az in availability_zones ~}
  - name: ${az}
    zone: ${az}
    type: Public
%{ endfor ~}