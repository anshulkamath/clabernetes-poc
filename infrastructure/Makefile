deploy:
	$(MAKE) -C terraform deploy

provision:
	ansible-galaxy install -r requirements.yml
	ansible-playbook -i terraform.yaml playbooks/provision.yml

destroy:
	$(MAKE) -C terraform destroy
