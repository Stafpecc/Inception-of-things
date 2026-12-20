VM := tariniB
VM_USER := tarini
SSH_PORT := 2222

.PHONY: all
all: install
	sg docker -c "$(MAKE) setup check"

.PHONY: vm-start
vm-start:
	VBoxManage startvm $(VM) --type headless

.PHONY: vm-stop
vm-stop:
	VBoxManage controlvm $(VM) acpipowerbutton

.PHONY: vm-status
vm-status:
	VBoxManage showvminfo $(VM) | grep -E 'Name|State|Memory size|Number of CPUs'

.PHONY: ssh
ssh:
	ssh -p $(SSH_PORT) $(VM_USER)@127.0.0.1

.PHONY: install
install:
	sudo bash scripts/install.sh

.PHONY: setup
setup:
	bash scripts/setup.sh

.PHONY: check
check:
	kubectl get ns
	kubectl get pods -n gitlab
	kubectl get pods -n argocd
	kubectl get application -n argocd
	kubectl get pods -n dev
	curl -s http://localhost:8888/

.PHONY: gitlab-password
gitlab-password:
	kubectl get secret gitlab-gitlab-initial-root-password -n gitlab -o jsonpath='{.data.password}' | base64 --decode
	@echo

.PHONY: clean
clean:
	k3d cluster delete iot

.PHONY: argocd-password
argocd-password:
	kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 --decode
	@echo

.PHONY: argocd-ui
argocd-ui:
	@echo "Argo CD UI: https://localhost:8080"
	@echo "Login: admin"
	@echo "Password: run make argocd-password in another terminal"
	kubectl port-forward svc/argocd-server -n argocd 8080:443

.PHONY: help
help:
	@echo "make vm-start        - start the manual VirtualBox VM"
	@echo "make vm-stop         - stop the manual VirtualBox VM"
	@echo "make vm-status       - show VM state"
	@echo "make ssh             - ssh into the VM"
	@echo "make install         - install Docker, K3d, kubectl and Helm inside the VM"
	@echo "make setup           - create K3d cluster, GitLab, Argo CD and application inside the VM"
	@echo "make check           - check namespaces, pods, application and HTTP response inside the VM"
	@echo "make gitlab-password - show the initial GitLab root password inside the VM"
	@echo "make clean           - delete the K3d cluster inside the VM"