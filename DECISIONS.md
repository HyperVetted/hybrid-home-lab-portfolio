# Architecture Decisions

Technical decisions for the lab.

| ID | Decision | Status | Rationale |
| --- | --- | --- | --- |
| ADR-002 | Self-hosted WireGuard hub on a single Azure Linux VM | Implemented | Private connectivity across networks. Accepts no high availability. |
| ADR-003 | Terraform for Azure; Linux routing and nftables for forwarding and filtering | Implemented | Separates cloud provisioning from guest networking. |
| ADR-004 | Build and validate by hand, then automate with cloud-init; Ansible later | In progress | Understand each layer before automating it. |
| ADR-005 | Split tunnel | Implemented, partly verified | Normal internet traffic stays off the hub. |
| ADR-006 | VNet `10.50.0.0/16`, subnet `10.50.1.0/24`, overlay `10.99.0.0/24` | Implemented | Checked against local and virtual network ranges to avoid overlap. |
| ADR-010 | RHEL 10 for the workload VM, hosted in VirtualBox on the Windows PC | Implemented | A separate, persistent Linux environment. |
| ADR-013 | Ubuntu Server 26.04 LTS for the hub | Implemented | Current LTS release for a long-lived infrastructure VM. |
| ADR-015 | Temporary SSH from named source addresses for bootstrap | Implemented; removal pending | Initial administration without open SSH. |
| ADR-017 | Target budget of $17/month | Target; actual spend to be reviewed | Drives VM size and deallocation choices. |
| ADR-018 | Generate each WireGuard key pair on its own device | Agreed | Private keys stay out of Git, Terraform state and cloud-init. |
| ADR-020 | Local Terraform state, excluded from Git | Implemented | Simple for one operator. Revisit remote state if access is shared. |
| ADR-025 | Terraform modules: `network`, `security`, `nva` | Implemented | Three clear units without over-engineering. |
| ADR-026 | SSH key authentication for the Linux hosts | Implemented | Avoids relying on passwords. |
| ADR-028 | Regular admin account with sudo; no direct root SSH | Agreed | Separates daily login from root. |
| ADR-029 | Disable SSH password login after key access works | Agreed; not yet verified | Removes password guessing. |
| ADR-032 | Terraform authenticates through Azure CLI sign-in | Implemented | No long-lived credentials in configuration. |
| ADR-035 | Regional resources in East US 2; resource group metadata in East US | Implemented | East US had capacity restrictions. |
| ADR-038 | `Standard_F1als_v7` hub VM (Gen2 image) | Implemented | Earlier sizes were blocked by capacity or quota. The size allow-list policy was widened only as far as needed. |
| ADR-039 | nftables forward chain uses `policy drop` | Implemented | Every allowed path is added deliberately. |
| ADR-040 | Hub private key stored in `wg0.conf`, root-only (mode 600) | Implemented | Simplest safe option for a single hub. |
| ADR-041 | Windows host is its own peer, `10.99.0.4` | Implemented | Keeps host and VM access separately controllable. |
| ADR-042 | MacBook may ping and SSH to the Linux VM; the VM and Windows host cannot start connections to other peers | Implemented and tested | A compromised endpoint cannot reach the others through the hub. |
| ADR-043 | Command-line and file access only; no remote desktop | Agreed | Fewer open ports and tools. |
