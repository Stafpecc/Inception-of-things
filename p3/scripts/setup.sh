
#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

docker info >/dev/null

if ! k3d cluster get iot >/dev/null 2>&1; then
    k3d cluster create iot -p "8888:80@loadbalancer" --wait
fi

kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace dev --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

kubectl wait --for=condition=Established crd/applications.argoproj.io --timeout=120s
kubectl wait --for=condition=Available deployment --all -n argocd --timeout=300s

kubectl apply -f "$SCRIPT_DIR/../confs/application.yaml"
kubectl wait application/playground -n argocd --for=jsonpath='{.status.sync.status}'=Synced --timeout=300s
kubectl wait application/playground -n argocd --for=jsonpath='{.status.health.status}'=Healthy --timeout=300s
timeout 120 bash -c 'until curl -fs http://localhost:8888/ >/dev/null; do sleep 1; done'

kubectl get ns
kubectl get pods -n argocd
kubectl get application -n argocd
kubectl get pods -n dev