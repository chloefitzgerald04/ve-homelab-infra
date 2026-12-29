# Homelab Infrastructure

This is a project that is used to configure my Proxmox homelab using Infrastructure as Code. It's aim is to simplify and speed up the deployment process of VMs, as well as reduce human error and allow for historical configuration viewing.

The homelab consists primarily of VMs running Flatcar Linux to host Docker containers running apps. It can also facilitate general purpose VMs to run apps that cannot be containerised.


## Setup
#### Network
![Homelab](src/homelab.drawio-2.svg)

| Node | Management | Data        | Storage    |
| ---- | ---------- | ----------- | ---------- |
| pve1 | 10.0.0.101 | 10.0.10.101 | 10.0.100.1 |
| pve2 | 10.0.0.102 | 10.0.10.102 | 10.0.100.2 |
| pve3 | 10.0.0.103 | 10.0.10.103 | 10.0.100.3 |

#### Nodes
Each node is a Lenovo M720q with an Intel i5-8500t and 32GB DDR4 Sodimm. They have a 256Gb M.2 Sata SSD for boot and a 1Tb Micron 3400 NVMe for bulk storage. The 1tb is used for shared storage with Ceph.

They all have 2 10Gbit fibre uplinks to an L3 switch and a single ethernet connection to a management switch.

## Workflow

### Directory layout
```
├── configs
│   ├── ansible      # Not in use yet. Playbooks
│   └── butane       # Igniton files for flatcar deployment
├── main.tf          
├── modules 
│   ├── backups      # Specifies backups for 
│   ├── existing     # Fetches all existing VMs/disks on PVE
│   ├── flatcar      # Creates and manages flatcar VMs
│   ├── imports      # Downloads .raw and .qcow2 disks
│   ├── storage      #  
│   ├── templates    # 
│   └── vms-bpg      # Creates other VMs, uses a different provider
├── providers.tf     # Settings for telmate/bpg
├── src              # Not relevant to the project, contains images.
├── vars.tf          # Variables for main.tf
└── *.auto.tfvars    # Desired infrastructure
```

### Terraform

```mermaid
flowchart TD
    A([User makes changes]) --> B[Git commit + pull request]
    B --> C[GHA: Terraform validate + plan]
    C --> D[User reviews plan]
    D --> E{Merge?}
    E -- No --> A
    E -- Yes --> F[GHA: Terraform apply]
```

Both workflows use a cloud hosted runner and connect to the homelab over a WireGuard tunnel. State is stored in Backblaze B2 encrypted bucket. Pushing directly to `main` also triggers an apply.

Two proxmox providers are used in this project, [Telmate](https://registry.terraform.io/providers/Telmate/proxmox/latest/docs) and [BPG](https://registry.terraform.io/providers/bpg/proxmox/latest/docs). Ideally BPG would be the sole provider for simplicity but it does not easily work with Flatcar deployment.

### Flatcar

Flatcar is an immutable, minimal Linux OS specifically designed for container workloads. It is configured with a system called Ignition, it runns similarly to unattend.xml on Windows or kickstart.cfg on RHEL.

However unlike the afforementioned answer files Ignition runs at first boot __not__ in the installer. You can initiate Ignition on Proxmox by either a Snippet or using a CloudInit disk. Snippets its the easiest way and built into the `qm create` command. Unfortunately, the API currently does not support uploading Snippets so SSH to the nodes would be required.

CloudInit is the next option. The `flatcar` module first converts the Butane (YAML) file into an Ignition file using the [ct](https://registry.terraform.io/providers/poseidon/ct/latest/docs/data-sources/ct_config) provider. This ignition config is added into the `user-data` file and the `meta-data` file is populated with the hostname of the VM and an instance_id which is a hash of the `user-data` file.

The base Flatcar image is downloaded as a .raw disk which is then added to a template that is cloned any time an additional Flatcar machine is needed.

In this project each Flatcar VM pulls a private Git repo with a docker-compose.yaml and any ancillary files in. Syncthing is used to store configuration for files with a database so setup interaction is minimal after first install. It uses a global state held in VE-NAS-01 which is copied to the Flatcar VM before the service containers are spun up. This bypasses any I/O degredation in Docker caused by a remote config. 



