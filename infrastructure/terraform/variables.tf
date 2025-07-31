variable "cluster_size" {
  default     = 3
  description = "The number of nodes in the cluster"
  type        = number
}

variable "instance_type" {
  default     = "c1a.4x"
  description = "The instance type to use for the nodes"
  type        = string
}

variable "region" {
  default     = "us-east1-a"
  description = "The region to deploy instances is"
  type        = string
}

variable "project_id" {
  description = "The project ID to deploy the instances into"
  type        = string
  nullable    = false
}

variable "ssh_public_key" {
  default     = "~/.ssh/id_ed25519.pub"
  description = "The local path the SSH public key"
  type        = string
}

variable "subnet_id" {
  description = "The ID of the subnet to put the nodes in"
  type        = string
  nullable    = false
}
