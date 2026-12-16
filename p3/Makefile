PART   := P3
SERVER := madelvinS
CLEAN  := .vagrant

GREEN  := \033[1;32m
YELLOW := \033[1;33m
RED    := \033[1;31m
CYAN   := \033[1;36m
RESET  := \033[0m

.SILENT:
.PHONY: all up halt reload destroy re status ssh-server nodes clean help setup apps

all: up

up:
	printf "$(GREEN)Starting...$(RESET)\n"
	vagrant up

halt:
	printf "$(YELLOW)Stopping...$(RESET)\n"
	vagrant halt

reload:
	printf "$(YELLOW)Reloading...$(RESET)\n"
	vagrant reload

destroy:
	printf "$(RED)Destroying...$(RESET)\n"
	vagrant destroy -f

re: destroy up

status:
	vagrant status

ssh-server:
	vagrant ssh $(SERVER)

nodes:
	vagrant ssh $(SERVER) -c "kubectl get nodes -o wide"

clean: destroy
	rm -rf $(CLEAN)

help:
	printf "$(CYAN)Inception-of-Things - $(PART)$(RESET)\n\n"
	printf "  make up          create / start the VM(s)\n"
	printf "  make halt        stop the VM(s)\n"
	printf "  make reload      restart the VM(s)\n"
	printf "  make destroy     delete the VM(s)\n"
	printf "  make re          destroy + up\n"
	printf "  make status      show the VM(s) state\n"
	printf "  make ssh-server  ssh into the server\n"
	printf "  make nodes       list the cluster nodes\n"
	printf "  make clean       destroy + remove local files\n"
	printf "  make setup       create the k3d cluster + Argo CD\n"
	printf "  make apps        show the Argo CD app and the dev namespace\n"

setup:
	vagrant ssh $(SERVER) -c "bash /vagrant/scripts/setup.sh"

apps:
	vagrant ssh $(SERVER) -c "kubectl get application -n argocd; kubectl get all -n dev"
