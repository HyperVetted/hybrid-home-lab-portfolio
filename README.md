# My Hybrid Home Lab: Azure WireGuard Hub

I built and run this lab: a MacBook, a Windows PC and a RHEL VM connected through a WireGuard hub on an Azure Linux VM. The Azure side is Terraform; the hub drops all traffic between devices unless I allow it.

```mermaid
flowchart LR
    Mac["MacBook<br/>10.99.0.2"]
    Win["Windows host<br/>10.99.0.4"]
    Lin["RHEL 10 VM on the Windows PC<br/>10.99.0.3"]

    subgraph Azure["Microsoft Azure: VNet 10.50.0.0/16"]
        NSG["NSG<br/>named source addresses only"]
        Hub["Ubuntu hub 10.99.0.1<br/>WireGuard + nftables<br/>forward policy: drop"]
        NSG --> Hub
    end

    Mac <-->|WireGuard| NSG
    Win <-->|WireGuard| NSG
    Lin <-->|WireGuard| NSG
```

| New connections between peers | Allowed (replies return) |
| --- | --- |
| MacBook to Windows host | ping, SMB (445), SSH (22) |
| MacBook to Linux VM | ping, SSH (22) |
| Everything else | dropped |

Split tunnel: only `10.99.0.0/24` is routed through the hub.

**Skills:** Terraform, Azure networking, Linux routing, nftables, WireGuard, troubleshooting.

## Design

- **Hub-and-spoke.** Devices connect outbound, so no home router ports are opened.
- **Two firewall layers.** The Azure NSG filters who reaches the hub; nftables filters what crosses inside the tunnel.
- **Keys stay on their device.** None are in Git or Terraform state.
- **Cost over availability.** One small VM, deallocated when idle.

## Status

| State | Items |
| --- | --- |
| Verified | Terraform deployment; all three devices connected; MacBook reaches both hosts; tested blocked paths stayed blocked; hub survives a reboot |
| Partly verified | SSH and file-share logins and VM reboot recovery (observed, output not captured); split tunnel (route checked, public IP not compared) |
| Next | Remove public SSH; harden the Linux VM; automate hub setup with cloud-init |

## Read more

- [Troubleshooting cases](docs/troubleshooting.md): eight real faults and how I solved them
- [Hub firewall rules](firewall/lab_fw.nft): the nftables policy, default drop with explicit allows
- [Architecture](docs/architecture.md), [network design](docs/network-design.md), [security](docs/security.md)
- [Validation results](docs/validation.md), [operations](docs/operations.md)
- [Decisions](DECISIONS.md), [roadmap](ROADMAP.md)

## Deploy

Terraform builds the **Azure side only**. WireGuard is configured by hand (keys never enter the repo); the nftables policy is in [`firewall/lab_fw.nft`](firewall/lab_fw.nft).

1. Copy [`terraform/terraform.tfvars.example`](terraform/terraform.tfvars.example) to `terraform.tfvars` and set your values.
2. `az login`, then set `ARM_SUBSCRIPTION_ID`.
3. In `terraform/`: `terraform init`, `terraform plan`, review, then `terraform apply`. **This creates billable resources.**

---

I wrote the Terraform and ran the applies myself, and used AI assistants for documentation and troubleshooting.
