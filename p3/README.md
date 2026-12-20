# RESSOURCES

https://k3d.io/stable/#requirements

https://about.gitlab.com/fr-fr/topics/gitops/

https://argo-cd.readthedocs.io/en/stable/

# Demonstration commands

In VM :

```bash
cd p3
make install
sg docker -c 'make setup'
make check
kubectl get ns
kubectl get pods -n argocd
kubectl get application -n argocd
kubectl get pods -n dev
curl http://localhost:8888/
```

Argo CD interface, in two VM terminals :

```bash
make argocd-password
make argocd-ui
```

Then open `https://localhost:8080` using the login `admin`.

Switching from v1 to v2, in the `tarini-iot` clone :

```bash
sed -i 's/playground:v1/playground:v2/' deployment.yaml
git commit -am v2
git push
kubectl get pods -n dev -w
curl http://localhost:8888/
```