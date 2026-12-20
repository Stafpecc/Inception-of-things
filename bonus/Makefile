.SILENT:

PURPLE  := $(shell printf '\033[1;35m')
GREEN   := $(shell printf '\033[1;32m')
RED     := $(shell printf '\033[1;31m')
YELLOW  := $(shell printf '\033[1;33m')
CYAN    := $(shell printf '\033[1;36m')
RESET   := $(shell printf '\033[0m')

CLUSTER := iot

.PHONY: all
all: install
	sg docker -c "$(MAKE) setup check"

.PHONY: install
install:
	echo "$(GREEN)Installing Docker, K3d, kubectl and Helm...$(RESET)"
	sudo bash scripts/install.sh

.PHONY: setup
setup:
	echo "$(GREEN)Creating cluster, GitLab, Argo CD and application...$(RESET)"
	bash scripts/setup.sh

.PHONY: start
start:
	echo "$(GREEN)Starting cluster...$(RESET)"
	k3d cluster start $(CLUSTER)

.PHONY: stop
stop:
	echo "$(YELLOW)Stopping cluster...$(RESET)"
	k3d cluster stop $(CLUSTER)

.PHONY: re
re:
	$(MAKE) clean
	$(MAKE) setup

.PHONY: check
check:
	echo "$(CYAN)Namespaces:$(RESET)"
	kubectl get ns
	echo "$(CYAN)GitLab pods:$(RESET)"
	kubectl get pods -n gitlab
	echo "$(CYAN)Argo CD pods:$(RESET)"
	kubectl get pods -n argocd
	echo "$(CYAN)Argo CD application:$(RESET)"
	kubectl get application -n argocd
	echo "$(CYAN)Dev pods:$(RESET)"
	kubectl get pods -n dev
	echo "$(CYAN)Application response:$(RESET)"
	curl -s http://localhost:8888/
	echo ""

.PHONY: gitlab-password
gitlab-password:
	echo "$(CYAN)GitLab root password:$(RESET)"
	kubectl get secret gitlab-gitlab-initial-root-password -n gitlab -o jsonpath='{.data.password}' | base64 --decode
	echo ""

.PHONY: argocd-password
argocd-password:
	echo "$(CYAN)Argo CD admin password:$(RESET)"
	kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath='{.data.password}' | base64 --decode
	echo ""

.PHONY: argocd-ui
argocd-ui:
	echo "$(CYAN)Argo CD UI: https://localhost:8080$(RESET)"
	echo "Login: admin"
	echo "Password: run make argocd-password in another terminal"
	kubectl port-forward svc/argocd-server -n argocd 8080:443

.PHONY: clean
clean:
	echo "$(RED)Deleting cluster...$(RESET)"
	k3d cluster delete $(CLUSTER)

.PHONY: help
help:
	echo "$(PURPLE)╔══════════════════════════════════════════╗$(RESET)"
	echo "$(PURPLE)║       Inception-of-Things - Bonus        ║$(RESET)"
	echo "$(PURPLE)╚══════════════════════════════════════════╝$(RESET)"
	echo ""
	echo "$(GREEN)Cluster lifecycle:$(RESET)"
	echo "  make install          - install Docker, K3d, kubectl and Helm"
	echo "  make setup            - create cluster, GitLab, Argo CD and application"
	echo "  make start            - start the stopped cluster"
	echo "  make stop             - stop the cluster without deleting it"
	echo "  make re               - clean + setup (fresh rebuild)"
	echo ""
	echo "$(YELLOW)Inspect:$(RESET)"
	echo "  make check            - show namespaces, pods, application and HTTP response"
	echo ""
	echo "$(CYAN)Access:$(RESET)"
	echo "  make gitlab-password  - show the initial GitLab root password"
	echo "  make argocd-password  - show the initial Argo CD admin password"
	echo "  make argocd-ui        - open the Argo CD UI on https://localhost:8080"
	echo ""
	echo "$(RED)Cleanup:$(RESET)"
	echo "  make clean            - delete the cluster"
