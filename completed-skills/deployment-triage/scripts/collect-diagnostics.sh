#!/usr/bin/env bash
# Collects read-only diagnostics for one Deployment.
# Usage: collect-diagnostics.sh <namespace> <deployment>
set -euo pipefail

NAMESPACE="$1"
DEPLOYMENT="$2"

echo "=== Deployment ==="
kubectl get deployment "$DEPLOYMENT" --namespace "$NAMESPACE"

echo
echo "=== Pods ==="
kubectl get pods --namespace "$NAMESPACE" --selector "app=$DEPLOYMENT"

echo
echo "=== Warning events ==="
kubectl get events --namespace "$NAMESPACE" --field-selector type=Warning

echo
echo "=== Logs (last 20 lines) ==="
kubectl logs "deployment/$DEPLOYMENT" --namespace "$NAMESPACE" --tail=20 || true
