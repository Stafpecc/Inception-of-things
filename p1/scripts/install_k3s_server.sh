#!/bin/bash
set -euo pipefail

: "${K3S_TOKEN:?K3S_TOKEN manquant}"

dnf --disablerepo='*' --enablerepo=baseos install -y "kernel-modules-extra-$(uname -r)"
modprobe br_netfilter
modprobe vxlan

curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="server --selinux --node-ip=192.168.56.110 --flannel-iface=eth1 --tls-san=192.168.56.110 --disable traefik --disable servicelb --disable metrics-server --write-kubeconfig-mode=644" sh -
