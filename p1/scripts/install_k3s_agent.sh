#!/bin/bash
set -euo pipefail

dnf --disablerepo='*' --enablerepo=baseos install -y "kernel-modules-extra-$(uname -r)"
modprobe br_netfilter
modprobe vxlan

for i in $(seq 1 60); do
  [ -s /vagrant/node-token ] && break
  sleep 5
done
test -s /vagrant/node-token
TOKEN=$(cat /vagrant/node-token)

curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="agent --selinux --node-ip=192.168.56.111 --flannel-iface=eth1" K3S_URL="https://192.168.56.110:6443" K3S_TOKEN="$TOKEN" sh -