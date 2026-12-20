# RESSOURCES

- [Chart Helm GitLab](https://docs.gitlab.com/charts/)
- [CD](https://argo-cd.readthedocs.io/en/stable/getting_started/)
- [K3d](https://k3d.io/)

# Demonstration commands

In VM :

```bash
cd bonus
make install
sg docker -c 'make setup'
make check
kubectl get ns
kubectl get pods -n gitlab
kubectl get pods -n argocd
kubectl get application -n argocd
kubectl get pods -n dev
helm list -n gitlab
curl http://localhost:8888/
```

Interfaces, in terminals separate from the VM :

```bash
make gitlab-password
make argocd-password
make argocd-ui
```

GitLab : `http://gitlab.127.0.0.1.nip.io`, login `root`.

Argo CD : `https://localhost:8080`, login `admin`.

Transition from v1 to v2 via the local GitLab :

```bash
git clone http://gitlab.127.0.0.1.nip.io/root/tarini-iot.git
cd tarini-iot
sed -i 's/playground:v1/playground:v2/' deployment.yaml
git commit -am v2
git push
kubectl get pods -n dev -w
curl http://localhost:8888/
```