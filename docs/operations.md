# Operations

## Resources

All in resource group `rg-vpn-lab`.

| Resource | Name | Notes |
| --- | --- | --- |
| Virtual network | `vpn-vnet` | `10.50.0.0/16` |
| Subnet | `vpn-snet` | `10.50.1.0/24` |
| Network security group | `nva-nsg` | UDP 51820 and TCP 22 from named locations only |
| Public IP | `nva-pip` | Static, Standard SKU |
| Network interface | `nva-nic` | Static `10.50.1.4` |
| Linux VM | `nva-vm` | 30 GB Standard_LRS OS disk |

Managed outside Terraform: an allowed-VM-sizes policy assignment (`lab-allowed-vm-sizes`, extended to permit the hub size) and a portal dashboard (`vpn-lab-dashboard`).

## Changing who can connect

`bootstrap_ssh_cidr` in the Git-ignored `terraform.tfvars` is a map of named locations to `x.x.x.x/32` addresses. `terraform/main.tf` selects which entries apply to both the WireGuard and SSH rules.

1. Get the current public IPv4 address, with any VPN off.
2. Update the map (and the list in `main.tf` for a new name).
3. `terraform plan -out=tfplan`, expecting one in-place NSG change.
4. `terraform apply tfplan`.

An SSH or tunnel timeout after changing networks usually means the allowed address is stale.

## Start, stop, remove

```text
az vm start -g rg-vpn-lab -n nva-vm
az vm deallocate -g rg-vpn-lab -n nva-vm
az vm list -g rg-vpn-lab -d -o table
terraform plan
```

| Action | Still billed |
| --- | --- |
| Shut down inside the OS | Compute, IP, disk |
| Deallocate | IP, disk |
| `terraform destroy` | Nothing from these resources |

Deallocate for short idle periods and confirm the state reads `VM deallocated`. A restart can fail on Azure capacity.

Before a destroy: save anything needed from the disk (including WireGuard configuration), delete the dashboard (it blocks resource group deletion), and keep the state file. A rebuild gets a new public IP, so peer endpoints must be updated. The policy change is not removed by a destroy.
