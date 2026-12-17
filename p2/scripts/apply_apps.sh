#!/bin/bash
set -euo pipefail

export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
KUBECTL=/usr/local/bin/kubectl

for i in $(seq 1 60); do
  "$KUBECTL" get nodes >/dev/null 2>&1 && break
  sleep 5
done
"$KUBECTL" get nodes

"$KUBECTL" apply -f /vagrant/confs/

"$KUBECTL" rollout status deployment/app1-deployment --timeout=300s
"$KUBECTL" rollout status deployment/app2-deployment --timeout=300s
"$KUBECTL" rollout status deployment/app3-deployment --timeout=300s

"$KUBECTL" get pods
"$KUBECTL" get ingress