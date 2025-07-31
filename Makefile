deploy:
	$(MAKE) -C infrastructure deploy

provision:
	$(MAKE) -C infrastructure provision

destroy:
	$(MAKE) -C infrastructure destroy

cluster-ip:
	@echo export CLUSTER_IP=`cd infrastructure/terraform && terraform output -json | jq -r '.cluster.value[] | select(.name == "node-0") | .public_ipv4.address'`
