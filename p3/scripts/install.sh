#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

TARGET_USER="${1:-${SUDO_USER:?give the user to add to the docker group}}"

echo "==> Docker"
curl -fsSL https://get.docker.com | sh
usermod -aG docker "$TARGET_USER"

echo "==> k3d"
curl -fsSL https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

echo "==> kubectl"
KUBECTL_VERSION="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
curl -fsSLo /tmp/kubectl "https://dl.k8s.io/release/$KUBECTL_VERSION/bin/linux/amd64/kubectl"
install -m 0755 /tmp/kubectl /usr/local/bin/kubectl
rm /tmp/kubectl

echo "Done. Log out and back in for the docker group to apply to $TARGET_USER."
