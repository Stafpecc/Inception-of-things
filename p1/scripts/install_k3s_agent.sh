#!/bin/bash
set -euo pipefail

: "${K3S_TOKEN:?K3S_TOKEN manquant}"

dnf --disablerepo='*' --enablerepo=baseos install -y "kernel-modules-extra-$(uname -r)"
modprobe br_netfilter
modprobe vxlan

curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="agent --selinux --node-ip=192.168.56.111 --flannel-iface=eth1" K3S_URL="https://192.168.56.110:6443" sh -
