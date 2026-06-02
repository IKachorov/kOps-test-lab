#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="$1"
KOPS_STATE_BUCKET="$2"

export KOPS_STATE_STORE="s3://${KOPS_STATE_BUCKET}"
export AWS_DEFAULT_REGION="${3:-us-east-1}"

command -v kops >/dev/null 2>&1 || { echo "ERROR: kops is not installed"; exit 1; }

echo "Deleting cluster ${CLUSTER_NAME}..."
kops delete cluster "${CLUSTER_NAME}" --yes