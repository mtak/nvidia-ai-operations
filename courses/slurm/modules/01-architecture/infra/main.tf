terraform {
  required_version = ">= 1.5, < 2.0"
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "= 0.84.0"
    }
  }
}

provider "proxmox" {
  insecure = false
}

variable "lab" {
  type = object({
    node        = string
    template_id = number
    first_id    = number
    datastore   = string
    bridge      = string
    subnet      = string
    gateway     = string
    resolver    = string
    public_key  = string
  })
  validation {
    condition = try(
      cidrnetmask(var.lab.subnet) != "" &&
      cidrhost(var.lab.subnet, 0) == split("/", var.lab.subnet)[0] &&
      tonumber(split("/", var.lab.subnet)[1]) <= 27 &&
      var.lab.first_id >= 100 && floor(var.lab.first_id) == var.lab.first_id &&
      !contains(range(var.lab.first_id, var.lab.first_id + 4), var.lab.template_id) &&
      !contains([for i in range(10, 14) : cidrhost(var.lab.subnet, i)], var.lab.gateway) &&
      !contains([for i in range(10, 14) : cidrhost(var.lab.subnet, i)], var.lab.resolver),
    false)
    error_message = "Use an aligned IPv4 subnet /27 or larger, free offsets 10–13 and four distinct clone IDs outside the template."
  }
}

locals {
  guests = {
    ctl01   = { offset = 0, cores = 2, mib = 2048, gib = 16 }
    login01 = { offset = 1, cores = 2, mib = 2048, gib = 16 }
    cpu01   = { offset = 2, cores = 4, mib = 4096, gib = 24 }
    cpu02   = { offset = 3, cores = 4, mib = 4096, gib = 24 }
  }
  addresses = { for name, spec in local.guests : name => cidrhost(var.lab.subnet, 10 + spec.offset) }
}

resource "proxmox_virtual_environment_vm" "guest" {
  for_each  = local.guests
  name      = each.key
  node_name = var.lab.node
  vm_id     = var.lab.first_id + each.value.offset
  started   = true

  clone {
    vm_id        = var.lab.template_id
    full         = true
    datastore_id = var.lab.datastore
  }
  cpu {
    cores   = each.value.cores
    sockets = 1
  }
  memory {
    dedicated = each.value.mib
  }
  disk {
    interface    = "scsi0"
    datastore_id = var.lab.datastore
    size         = each.value.gib
  }
  network_device {
    bridge = var.lab.bridge
    model  = "virtio"
  }
  initialization {
    datastore_id = var.lab.datastore
    interface    = "ide2"
    dns {
      domain  = "slurm.example.test"
      servers = [var.lab.resolver]
    }
    ip_config {
      ipv4 {
        address = format("%s/%s", local.addresses[each.key], split("/", var.lab.subnet)[1])
        gateway = var.lab.gateway
      }
    }
    user_account {
      username = "labadmin"
      keys     = [trimspace(file(pathexpand(var.lab.public_key)))]
    }
  }
}

output "inventory" {
  value = {
    all = {
      vars = { ansible_user = "labadmin" }
      children = {
        controller = { hosts = { ctl01 = { ansible_host = local.addresses.ctl01 } } }
        submit     = { hosts = { login01 = { ansible_host = local.addresses.login01 } } }
        compute    = { hosts = { for n in ["cpu01", "cpu02"] : n => { ansible_host = local.addresses[n] } } }
      }
    }
  }
}
