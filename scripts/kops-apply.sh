#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="$1"
KOPS_STATE_BUCKET="$2"
MODULE_PATH="$3"

export KOPS_STATE_STORE="s3://${KOPS_STATE_BUCKET}"

 

mkdir -p "${MODULE_PATH}/rendered"

echo "Using KOPS_STATE_STORE=${KOPS_STATE_STORE}"
echo "Applying cluster manifests..."

kops replace -f "${MODULE_PATH}/rendered/cluster.yaml" --force
kops replace -f "${MODULE_PATH}/rendered/ig-control-plane.yaml" --force
kops replace -f "${MODULE_PATH}/rendered/ig-nodes.yaml" --force

echo "Updating cluster..."
kops update cluster "${CLUSTER_NAME}" --yes --admin

echo "Waiting for cluster to be ready..."
kops validate cluster "${CLUSTER_NAME}" --wait 10m

echo "Scaling CoreDNS to 1 replica..."
kubectl scale deployment coredns-autoscaler -n kube-system --replicas=0
kubectl scale deployment coredns -n kube-system --replicas=1

echo "Cluster creation triggered."
echo "You can later validate with:"
echo "  kops validate cluster --name ${CLUSTER_NAME}"