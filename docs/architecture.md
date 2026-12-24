# Architecture

A hub-and-spoke WireGuard VPN. A single Linux VM in Azure relays and filters traffic between a MacBook, a Windows host and a Linux VM running on that host.

**Status:** hub and all three peers working. VM hardening, removal of public SSH and bootstrap automation are open.

## Components

| Area | Choice | Why |
| --- | --- | --- |
| Cloud | Azure, East US 2 (resource group metadata in East US) | Moved after capacity limits in East US |
| VPN hub | Ubuntu Server 26.04 LTS, `Standard_F1als_v7` (1 vCPU, 2 GB) | Smallest size usable under this subscription's capacity, quota and policy limits |
| Provisioning | Terraform, local state kept out of Git | Repeatable, reviewable changes |
| VPN | WireGuard, split tunnel | Only private traffic uses the hub |
| Forwarding and filtering | Linux IP forwarding and nftables | Deny by default |
| Management target | Windows Home host: files over SMB, tools over OpenSSH | Command-line workflow; desktop control is out of scope (ADR-043) |
| Workload | RHEL 10.3 VM on VirtualBox | Separate Linux environment |

## Terraform layout

| Module | Contents |
| --- | --- |
| `network` | VNet and subnet |
| `security` | Network security group and inbound rules |
| `nva` | Public IP, network interface, Linux VM and OS disk |

State can hold sensitive values, so it stays local and is excluded from Git. Every plan is reviewed before it is applied. WireGuard private keys never enter Terraform.

## Cost

The target is $17 per month. The hub size has an indicative list price of about $0.0605 per hour (unverified), roughly $44 per month if left running, plus disk and public IP. The VM is therefore deallocated when idle.
