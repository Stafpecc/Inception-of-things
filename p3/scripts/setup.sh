#!/bin/bash
set -euo pipefail

CLUSTER=iot
CONFS="$(dirname "$(realpath "$0")")/../confs"

echo "==> k3d cluster '$CLUSTER' (port 8888 -> cluster port 80)"
k3d cluster get "$CLUSTER" >/dev/null 2>&1 \
  || k3d cluster create "$CLUSTER" -p "8888:80@loadbalancer" --wait

echo "==> Namespaces"
for ns in argocd dev; do
  kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f -
done

echo "==> Argo CD"
kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --for=condition=Established crd/applications.argoproj.io --timeout=120s
kubectl wait --for=condition=Available deployment --all -n argocd --timeout=300s

echo "==> Application (Argo CD now syncs the dev namespace from Git)"
kubectl apply -f "$CONFS/application.yaml"

echo
echo "Argo CD admin password:"
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d
echo
