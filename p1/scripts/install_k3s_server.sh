#!/bin/bash
set -euo pipefail

TOKEN_SRC=/var/lib/rancher/k3s/server/node-token
TOKEN_SHARED=/vagrant/node-token

rm -f "$TOKEN_SHARED"

install -D -m 644 /vagrant/confs/server.yaml /etc/rancher/k3s/config.yaml
curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="--node-ip=$NODE_IP --tls-san=$NODE_IP" sh -

until [ -f "$TOKEN_SRC" ]; do sleep 1; done
cp "$TOKEN_SRC" "$TOKEN_SHARED"
