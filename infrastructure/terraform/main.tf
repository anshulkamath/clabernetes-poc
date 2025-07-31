terraform {
  required_providers {
    crusoe = {
      source = "registry.terraform.io/crusoecloud/crusoe"
    }
    ansible = {
      version = "~> 1.3.0"
      source  = "ansible/ansible"
    }
  }
}

resource "crusoe_compute_instance" "nodes" {
  count      = var.cluster_size
  name       = "node-${count.index}"
  type       = var.instance_type
  ssh_key    = file(var.ssh_public_key)
  location   = var.region
  image      = "ubuntu22.04:latest"
  project_id = var.project_id
  network_interfaces = [{
    subnet = var.subnet_id
    public_ipv4 = {
      type = "static"
    }
  }]
}

resource "ansible_host" "k3s_cluster" {
  depends_on = [crusoe_compute_instance.nodes]
  for_each = { for k, v in crusoe_compute_instance.nodes : k => {
    name       = v.name
    private_ip = v.network_interfaces[0].private_ipv4.address
    public_ip  = v.network_interfaces[0].public_ipv4.address
    group      = v.name == "node-0" ? "k3s_server" : "k3s_agent"
  } }

  name   = each.value.name
  groups = [each.value.group]

  variables = {
    ip           = each.value.private_ip
    ansible_host = each.value.public_ip
  }
}

output "cluster" {
  value = [for node in crusoe_compute_instance.nodes : {
    "name" : node.name
    "public_ipv4" : node.network_interfaces[0].public_ipv4
    "private_ipv4" : node.network_interfaces[0].private_ipv4
  }]
}
