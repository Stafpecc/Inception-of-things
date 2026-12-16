#!/bin/bash
set -euo pipefail

install -d /etc/rancher/k3s
cat > /etc/rancher/k3s/config.yaml <<CONF
node-ip: $NODE_IP
tls-san: [$NODE_IP]
flannel-iface: enp0s8
write-kubeconfig-mode: "0644"
disable: [metrics-server]
CONF

curl -sfL https://get.k3s.io | sh -

echo "Waiting for the node to be Ready..."
until kubectl get nodes 2>/dev/null | grep -qw Ready; do sleep 2; done

kubectl apply -f /vagrant/confs/
