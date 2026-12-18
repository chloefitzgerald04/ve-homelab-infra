terraform {
  required_providers {
    bpg = {
      source = "bpg/proxmox"
      version = "0.126.0"
    }
  }
}


data "proxmox_virtual_environment_vms" "all" {
  provider = bpg
  
}

