#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFS_DIR="$SCRIPT_DIR/../confs"

docker info >/dev/null

if ! k3d cluster get iot >/dev/null 2>&1; then
    k3d cluster create iot \
      -p "80:80@loadbalancer" \
      -p "8888:80@loadbalancer" \
      --wait
fi

for ns in argocd dev gitlab; do
    kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f -
done

kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --for=condition=Established crd/applications.argoproj.io --timeout=120s
kubectl wait --for=condition=Available deployment --all -n argocd --timeout=300s

kubectl apply -f "$CONFS_DIR/dependencies.yaml"
kubectl rollout status deployment/gitlab-postgresql -n gitlab --timeout=300s
kubectl rollout status deployment/gitlab-redis-master -n gitlab --timeout=300s
kubectl rollout status deployment/gitlab-minio -n gitlab --timeout=300s
kubectl wait --for=condition=complete job/gitlab-minio-buckets -n gitlab --timeout=300s

helm repo add gitlab https://charts.gitlab.io/ || true
helm repo update
helm upgrade --install gitlab gitlab/gitlab \
  --namespace gitlab \
  --values "$CONFS_DIR/gitlab-values.yaml" \
  --timeout 15m

kubectl wait --for=condition=Available deployment --all -n gitlab --timeout=900s

kubectl wait --for=condition=complete job -l app=migrations -n gitlab --timeout=900s

for i in $(seq 1 60); do
  curl -fsS http://gitlab.127.0.0.1.nip.io/users/sign_in >/dev/null && break
  sleep 10
done

GITLAB_TOKEN=$(kubectl exec -i -n gitlab deployment/gitlab-webservice-default -c webservice -- \
  /srv/gitlab/bin/rails runner - <<'RUBY' | grep -oE 'glpat-[A-Za-z0-9_.-]+' | tail -n 1 || true
user = User.find_by_username!("root")
token = user.personal_access_tokens.create!(name: "setup", scopes: ["api", "write_repository"], expires_at: 1.day.from_now)
puts token.token
RUBY
)

if [ -z "$GITLAB_TOKEN" ]; then
  echo "Echec de creation du token GitLab" >&2
  exit 1
fi

curl -fsS --request POST \
  --header "Content-Type: application/json" \
  --header "Authorization: Bearer $GITLAB_TOKEN" \
  --data '{"name":"tarini-iot","path":"tarini-iot","visibility":"public"}' \
  http://gitlab.127.0.0.1.nip.io/api/v4/projects >/dev/null || true

TMP_REPO=$(mktemp -d)
cp "$CONFS_DIR"/app/*.yaml "$TMP_REPO"/
cd "$TMP_REPO"
git init -b main
git config user.email "tarini@student.42lyon.fr"
git config user.name "tarini"
git add .
git commit -m "Add playground application"
git remote add origin "http://oauth2:$GITLAB_TOKEN@gitlab.127.0.0.1.nip.io/root/tarini-iot.git"
git push -u origin main --force
cd - >/dev/null
rm -rf "$TMP_REPO"

kubectl apply -f "$CONFS_DIR/application.yaml"
kubectl wait application/playground -n argocd --for=jsonpath='{.status.sync.status}'=Synced --timeout=300s
kubectl wait application/playground -n argocd --for=jsonpath='{.status.health.status}'=Healthy --timeout=300s
timeout 120 bash -c 'until curl -fs http://localhost:8888/ >/dev/null; do sleep 1; done'

kubectl get ns
kubectl get pods -n gitlab
kubectl get pods -n argocd
kubectl get application -n argocd
kubectl get pods -n dev
curl -s http://localhost:8888/
