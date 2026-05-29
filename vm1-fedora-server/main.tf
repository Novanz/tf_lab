terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "0.7.1" # Locks exactly to the stable version
    }
  }
}

provider "libvirt" {
  uri = "qemu:///system"
}

resource "libvirt_network" "shared_network" {
  name      = "shared_net"
  mode      = "nat"
  domain    = "lab.local"
  addresses = ["10.17.3.0/24"]
}

resource "libvirt_volume" "fedora_base" {
  name   = "fedora-server-base.qcow2"
  pool   = "default"
  source = "https://mirror.23m.com/fedora/linux/releases/44/Cloud/x86_64/images/Fedora-Cloud-Base-Generic-44-1.7.x86_64.qcow2"
  format = "qcow2"
}

resource "libvirt_volume" "vm1_disk" {
  name           = "vm1-fedora-server.qcow2"
  base_volume_id = libvirt_volume.fedora_base.id
  pool           = "default"
  size           = 5368709120
}

resource "libvirt_cloudinit_disk" "vm1_ci" {
  name      = "vm1-fedora-server-cloudinit.iso"
  pool      = "default"
  user_data = templatefile("${path.module}/cloud_init.cfg.tpl", {
    ssh_key = trimspace(file(pathexpand("~/.ssh/id_ed25519.pub")))
  })
}

resource "libvirt_domain" "vm1" {
  name   = "fedora-server-1"
  vcpu   = 2
  memory = 2048

  cloudinit = libvirt_cloudinit_disk.vm1_ci.id

  network_interface {
    network_id     = libvirt_network.shared_network.id
    wait_for_lease = true
  }

  disk {
    volume_id = libvirt_volume.vm1_disk.id
  }

  console {
    type        = "pty"
    target_type = "serial"
    target_port = "0"
  }
}

output "vm1_ip" {
  value = libvirt_domain.vm1.network_interface[0].addresses[0]
}
