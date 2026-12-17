#!/bin/bash
set -euo pipefail

TARGET_USER="${1:-${SUDO_USER:-$USER}}"

dnf remove -y docker docker-client docker-client-latest docker-common docker-latest docker-latest-logrotate docker-logrotate docker-engine podman runc || true

dnf install -y dnf-plugins-core curl git "kernel-modules-extra-$(uname -r)"
dnf config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo
dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

modprobe br_netfilter || true
modprobe xt_addrtype || true

systemctl enable --now docker
usermod -aG docker "$TARGET_USER"

curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

curl -L -o /tmp/kubectl "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
install -o root -g root -m 0755 /tmp/kubectl /usr/local/bin/kubectl
rm -f /tmp/kubectl

curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

docker --version
k3d version
kubectl version --client
helm version