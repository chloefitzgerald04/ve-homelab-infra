terraform {
  required_providers {
    bpg = {
      source = "bpg/proxmox"
      version = "0.104.0"
    }
  }
}

locals {
  pbs_fingerprint = trimspace(file("configs/ansible/terraform/pbs_fingerprint.txt"))
  pbs_token       = trimspace(file("configs/ansible/terraform/pbs_token.txt"))
  pbs_tokenid     = trimspace(file("configs/ansible/terraform/pbs_tokenid.txt"))
}



resource "proxmox_storage_pbs" "pbs-01" {
    provider = bpg
  id        = "ve-pbs-01"
  server    = var.pbs_ip
  datastore = var.datastore

  username    = local.pbs_tokenid
  password    = local.pbs_token
  fingerprint = local.pbs_fingerprint

  content = ["backup"]

}



resource "proxmox_backup_job" "daily_backup" {
    provider = bpg
  id       = "daily-backup"
  schedule = "*-*-* 02:00"
  storage  = "ve-pbs-01"
  all      = true
  mode     = "snapshot"
  compress = "zstd"
}