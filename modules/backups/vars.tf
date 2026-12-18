variable "pbs_ip" {

}

variable "pbs_fingerprint" {
  sensitive   = true
  default     = ""
}
variable "pbs_tokenid" {
  sensitive   = true
  default     = ""
}
variable "pbs_token" {
  sensitive   = true
  default     = ""
}

variable "existing_vms"{
  type = map(string)
}
variable "iso_vms" {
  description = "Map of VMs from proxmox_virtual_environment_vm (bpg)"
  type = map(object({
    vm_id   = number
    node_name = string
  }))
}

variable "flatcar_vms" {
  description = "Map of VMs from proxmox_vm_qemu (telmate)"
  type = map(object({
    vmid   = number
    target_node = string
  }))
}

variable "datastore" {
  default = "ve-nas-01-smb"
}