VM := tariniP3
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
	kubectl get pods -n argocd
	kubectl get application -n argocd
	kubectl get pods -n dev
	curl -s http://localhost:8888/

.PHONY: clean
clean:
	k3d cluster delete iot

.PHONY: help
help:
	@echo "make vm-start  - start the manual VirtualBox VM"
	@echo "make vm-stop   - stop the manual VirtualBox VM"
	@echo "make vm-status - show VM state"
	@echo "make ssh       - ssh into the VM"
	@echo "make install   - install Docker, K3d and kubectl inside the VM"
	@echo "make setup     - create K3d cluster, Argo CD and application inside the VM"
	@echo "make check     - check namespaces, pods, application and HTTP response inside the VM"
	@echo "make clean     - delete the K3d cluster inside the VM"