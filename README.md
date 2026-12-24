# My Hybrid Home Lab: Azure WireGuard Hub

I built this lab to learn cloud networking and Linux by doing: a MacBook, a Windows PC and a RHEL VM connected through a WireGuard hub on an Azure Linux VM. The Azure side is Terraform. Between devices, the hub's forward chain drops everything except the flows listed below. I wrote the Terraform and ran the applies myself, and used AI assistants (Claude) to explain concepts, review my work and help keep the docs tidy.

I chose plain WireGuard over Tailscale or Azure VPN Gateway on purpose. I wanted hands-on, practical experience, and managed services would have hidden the parts I wanted to learn: keys, peer configs, IP forwarding, routing, nftables rules and tunnel troubleshooting.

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

**What this shows:** Terraform modules ([`terraform/`](terraform/)), nftables default-drop policy ([`firewall/lab_fw.nft`](firewall/lab_fw.nft)), WireGuard hub design ([`docs/network-design.md`](docs/network-design.md)), and real fault diagnosis ([`docs/troubleshooting.md`](docs/troubleshooting.md)).

## Design

- **Hub-and-spoke.** Devices connect outbound, so no home router ports are opened.
- **Two firewall layers.** The Azure NSG filters which public IPs can reach the hub; nftables filters what crosses inside the tunnel.
- **Known limits.** Public SSH to the hub remains for now because I administer it from multiple networks; it's key-authenticated and the NSG allow-lists only my known source IPs. Tunnel-only SSH, with on-demand NSG updates as the fallback, is the planned end-state. The NSG allow-list holds fixed public IPs, so a roaming device must be added by hand.
- **Keys stay on their device.** None are in Git or Terraform state.
- **Cost over availability.** One small VM, deallocated when idle. The target is about $17/month. Left running 24/7 the VM alone is roughly $44/month at list price (unverified), plus disk and public IP, which are billed even while it is deallocated ([`docs/architecture.md`](docs/architecture.md)).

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
- [Decisions](DECISIONS.md) (ADR numbers are not contiguous; gaps are decisions left out of this portfolio copy), [roadmap](ROADMAP.md)

## Deploy

Terraform builds the **Azure side only**. After `apply`, the hub is set up by hand: install WireGuard and nftables, enable IPv4 forwarding (`net.ipv4.ip_forward=1`), create `wg0` and add each peer by its public key. Keys are generated on each device and never enter the repo. The nftables policy is in [`firewall/lab_fw.nft`](firewall/lab_fw.nft); [`docs/network-design.md`](docs/network-design.md) and [`docs/operations.md`](docs/operations.md) cover the rest. No `wg0.conf` template is included yet.

**Prerequisites:** an Azure subscription, Azure CLI, Terraform, and WireGuard on each device.

1. Copy [`terraform/terraform.tfvars.example`](terraform/terraform.tfvars.example) to `terraform.tfvars` and set your values. All three `bootstrap_ssh_cidr` entries are required: your public IP at each place you connect from, as `x.x.x.x/32`.
2. `az login`, then set the `ARM_SUBSCRIPTION_ID` environment variable to your subscription ID.
3. In `terraform/`: `terraform init`, `terraform plan`, review, then `terraform apply`. **This creates billable resources.**
