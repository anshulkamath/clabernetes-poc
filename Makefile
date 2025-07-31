TOPO_FILE?=topology/ceos.yaml

all: deploy provision

.PHONY: deploy
deploy:
	$(MAKE) -C infrastructure deploy

.PHONY: provision
provision:
	$(MAKE) -C infrastructure provision

.PHONY: install
install:
	helmfile init
	helmfile apply

apply:
	./bin/clabverter.sh --stdout --naming non-prefixed --topologyFile $(TOPO_FILE) | kubectl apply -f -

destroy:
	$(MAKE) -C infrastructure destroy

cluster-ip:
	@echo export CLUSTER_IP=`cd infrastructure/terraform && terraform output -json | jq -r '.cluster.value[] | select(.name == "node-0") | .public_ipv4.address'`
