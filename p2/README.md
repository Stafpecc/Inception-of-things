# RESSOURCES

https://kubernetes.io/docs/concepts/workloads/controllers/deployment/

https://kubernetes.io/fr/docs/concepts/services-networking/service/

https://kubernetes.io/docs/concepts/services-networking/ingress/

https://hub.docker.com/r/nginxdemos/hello

# Demonstration commands

From Host :

```bash
cd ../p1
make halt
cd ../p2
make up
make status
make ssh-server
```

In `qutrucheS` :

```bash
hostname
cat /etc/redhat-release
ip a show eth1
sudo systemctl status k3s
kubectl get nodes -o wide
kubectl get all
kubectl get ingress
kubectl describe ingress apps-ingress
exit
```

From Host :

```bash
curl -H 'Host: app1.com' http://192.168.56.110
curl -H 'Host: app2.com' http://192.168.56.110
curl http://192.168.56.110
```