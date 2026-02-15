resource "proxmox_vm_qemu" "control_plane" {
  name        = "k8s-control-plane"
  target_node = "pve" # Adjust if your Proxmox node name is different
  vmid        = 200
  clone       = "ubuntu-2204-cloudinit"
  agent       = 1
  
  cores       = 2
  sockets     = 1
  memory      = 4096
  cpu         = "host"
  scsihw      = "virtio-scsi-pci"
  bootdisk    = "scsi0"

  disk {
    slot    = 0
    size    = "12G"
    type    = "scsi"
    storage = "local-lvm"
    iothread = 1
  }

  network {
    model  = "virtio"
    bridge = "vmbr0"
  }

  lifecycle {
    ignore_changes = [
      network,
    ]
  }

  # Cloud Init Settings
  os_type = "cloud-init"
  ciuser  = "ubuntu"
  sshkeys = var.ssh_public_key

  ipconfig0 = "ip=${var.k8s_master_ip},gw=${var.gateway}"

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file(var.ssh_private_key_path)
    host        = self.default_ipv4_address
  }

  provisioner "file" {
    source      = "scripts/setup_k8s.sh"
    destination = "/tmp/setup_k8s.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/setup_k8s.sh",
      "sudo /tmp/setup_k8s.sh"
    ]
  }
}

resource "proxmox_vm_qemu" "workers" {
  count       = 2
  name        = "k8s-worker-${count.index + 1}"
  target_node = "pve"
  vmid        = 201 + count.index
  clone       = "ubuntu-2204-cloudinit"
  agent       = 1

  cores       = 2
  sockets     = 1
  memory      = 4096
  cpu         = "host"
  scsihw      = "virtio-scsi-pci"
  bootdisk    = "scsi0"

  disk {
    slot    = 0
    size    = "12G"
    type    = "scsi"
    storage = "local-lvm"
    iothread = 1
  }

  network {
    model  = "virtio"
    bridge = "vmbr0"
  }

   lifecycle {
    ignore_changes = [
      network,
    ]
  }

  # Cloud Init Settings
  os_type = "cloud-init"
  ciuser  = "ubuntu"
  sshkeys = var.ssh_public_key

  ipconfig0 = "ip=${var.k8s_worker_ips[count.index]},gw=${var.gateway}"

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file(var.ssh_private_key_path)
    host        = self.default_ipv4_address
  }

  provisioner "file" {
    source      = "scripts/setup_k8s.sh"
    destination = "/tmp/setup_k8s.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/setup_k8s.sh",
      "sudo /tmp/setup_k8s.sh"
    ]
  }
}
