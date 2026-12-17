#!/bin/bash
set -e

if ! k3d cluster get iot >/dev/null 2>&1; then
    k3d cluster create iot \
      -p "80:80@loadbalancer" \
      -p "8888:80@loadbalancer" \
      --wait
fi

for ns in argocd dev gitlab; do
    kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f -
done

kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --for=condition=Established crd/applications.argoproj.io --timeout=120s
kubectl wait --for=condition=Available deployment --all -n argocd --timeout=300s