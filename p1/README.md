# Ressources

https://blog.stephane-robert.info/docs/infra-as-code/provisionnement/vagrant/

https://www.youtube.com/watch?v=5hmsWOmI2kY

https://docs.k3s.io/quick-start

# Demonstration commands

From host :

```bash
cd p1
make up
make status
make ssh-server
```

In `tariniS` :

```bash
hostname
cat /etc/redhat-release
ip a show eth1
sudo systemctl status k3s
kubectl get nodes -o wide
exit
```

From host :

```bash
make ssh-worker
```

In `tariniSW` :

```bash
hostname
cat /etc/redhat-release
ip a show eth1
sudo systemctl status k3s-agent
exit
```