#!/bin/bash
set -euo pipefail

TOKEN_SHARED=/vagrant/node-token

echo "Waiting for the server token..."
timeout 300 bash -c "until [ -f $TOKEN_SHARED ]; do sleep 1; done" \
  || { echo "No token from the server after 5 min" >&2; exit 1; }

install -D -m 644 /vagrant/confs/agent.yaml /etc/rancher/k3s/config.yaml
curl -sfL https://get.k3s.io | K3S_URL="https://$SERVER_IP:6443" K3S_TOKEN="$(cat "$TOKEN_SHARED")" INSTALL_K3S_EXEC="--node-ip=$NODE_IP" sh -
