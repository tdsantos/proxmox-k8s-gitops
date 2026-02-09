variable "pm_api_url" {
  description = "Proxmox API URL (e.g., https://192.168.0.30:8006/api2/json)"
  default     = "https://192.168.0.30:8006/api2/json"
}

variable "pm_user" {
  description = "Proxmox user (e.g., root@pam)"
  default     = "root@pam"
}

variable "pm_password" {
  description = "Proxmox user password"
  sensitive   = true
}

variable "ssh_public_key" {
  description = "SSH public key to inject into VMs"
  type        = string
}

variable "ssh_private_key_path" {
  description = "Path to SSH private key (used by Terraform to connect to VMs)"
  default     = "~/.ssh/id_proxmox_k8s"
}

variable "k8s_master_ip" {
  default = "192.168.0.32/24"
}

variable "k8s_worker_ips" {
  default = ["192.168.0.33/24", "192.168.0.34/24"]
}

variable "gateway" {
  default = "192.168.0.1"
}
