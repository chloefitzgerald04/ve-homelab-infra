terraform {
  required_providers {
    bpg = {
      source = "bpg/proxmox"
      version = "0.126.0"
    }
  }
}




resource "proxmox_storage_pbs" "pbs-01" {
  provider = bpg
  id        = "ve-pbs-01"
  server    = var.pbs_ip
  datastore = var.datastore

  username    = var.pbs_tokenid
  password    = var.pbs_token
  fingerprint = var.pbs_fingerprint

  content = ["backup"]

}



resource "proxmox_backup_job" "daily_backup" {
  provider = bpg
  id       = "daily-backup"
  schedule = "*-*-* 02:00"
  storage  = proxmox_storage_pbs.pbs-01.id
  all      = true
  exclude  = [ for k, v in var.existing_vms : k if can(regex("(?i)pbs", v)) ]
  mode     = "snapshot"
  compress = "zstd"
}