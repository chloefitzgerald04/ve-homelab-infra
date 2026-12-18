output "out_existing_vms" {
  value = {
    for vm in data.proxmox_virtual_environment_vms.all.vms :
    vm.vm_id => vm.name
  }
}