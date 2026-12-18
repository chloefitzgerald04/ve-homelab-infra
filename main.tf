terraform {
  backend "s3" {
    endpoints {
      s3 = "https://s3.eu-central-003.backblazeb2.com"
    }
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
  }
  required_providers {
    telmate = {
      source = "telmate/proxmox"
      version = "3.0.2-rc10"
    }
    bpg = {
      source = "bpg/proxmox"
      version = "0.126.0"
    }
  }
}

module "proxmox_existing" {
  source           = "./modules/existing"
}

module "proxmox_storage" {
  source           = "./modules/storage"
  default_cifs     = var.default_cifs
  custom_cifs      = var.custom_cifs
  cifs_password    = var.cifs_password
}

module "proxmox_import" {
  source           = "./modules/imports"
  import_disks          = var.import_disks
  default_import        = var.default_import
}


module "proxmox_template" {
  source           = "./modules/templates"
  custom_templates          = var.custom_templates
  default_templates = var.default_templates
  imported_disk     = module.proxmox_import.out_import_id
}


module "proxmox_vm" {
  source           = "./modules/vms-bpg"
  iso_vms          = var.iso_vms
  default_vm       = var.default_vm
  template_id      = module.proxmox_template.out_template_id

}


module "proxmox_vm_flatcar" {
  source           = "./modules/flatcar"
  depends_on       = [module.proxmox_template]
  flatcar_vms      = var.flatcar_vms
  default_flatcar  = var.default_flatcar
  traefik_env      = var.traefik_env
  monitoring_env       = var.monitoring_env
  homelabv2_secret = var.homelabv2_secret
  share_password   = var.share_password
  template_id      = module.proxmox_template.out_template_id
  immich_password = var.immich_password
}
# module "high-availability" {
#   depends_on  = [module.proxmox_vm_flatcar, module.proxmox_vm]
#   source      = "./modules/high-availability"
#   flatcar_vms = module.proxmox_vm_flatcar.flatcar_vms
#   iso_vms     = module.proxmox_vm.iso_vms
# }

module "backups" {
  source           = "./modules/backups"
  pbs_ip           = module.proxmox_vm.out_vm_ip["VE-PBS-01"].ip
  datastore        = "ve-nas-01-smb" 
  iso_vms = {
    for k, v in module.proxmox_vm.iso_vms : k => {
      vm_id     = v.vm_id
      node_name = v.node_name
      vm_name   = v.name
    }
  }

  flatcar_vms = {
    for k, v in module.proxmox_vm_flatcar.flatcar_vms : k => {
      vmid        = v.vmid
      target_node = v.target_node
      vm_name     = keys(module.proxmox_vm_flatcar.flatcar_vms)
    }
  }
  pbs_fingerprint = var.pbs_fingerprint
  pbs_token       = var.pbs_token
  pbs_tokenid     = var.pbs_tokenid
  existing_vms    = module.proxmox_existing.out_existing_vms
}

