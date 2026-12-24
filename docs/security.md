# Security

## Layers

| Layer | Responsibility |
| --- | --- |
| Azure NSG | Admits WireGuard (UDP 51820) and temporary SSH (TCP 22) from named public IPs only |
| WireGuard | Authenticates each peer by its key and ties it to one VPN address |
| Hub nftables | Default drop on input and forward |
| Endpoint firewalls | Limit services to intended VPN sources |

The NSG sees only the encrypted tunnel. Rules about what travels inside it live on the hub and endpoints.

## Firewall policy

| Location | Allowed | State |
| --- | --- | --- |
| Hub input | Established/related, TCP 22, UDP 51820, ping, loopback | In place |
| Hub forward | MacBook to Windows host: ping, TCP 22 and 445 | In place |
| Hub forward | MacBook to Linux VM: ping, TCP 22 (ADR-042) | In place |
| Windows host | SMB, SSH and ping from the MacBook's VPN address | In place |
| Linux VM | SSH from the MacBook's VPN address only | Not done |

Return traffic for allowed connections is accepted. All other traffic between peers is dropped.

## Keys and access

- Each WireGuard key pair is generated on its own device. Only public keys are exchanged.
- No private keys in Git, Terraform state or cloud-init data.
- A regular admin account with sudo is used. Disallowing direct root SSH login is the intended setting (not verified).

## Open items

- Remove the public SSH rule now that management over the VPN works.
- Harden the Linux VM. Traffic between it and its Windows host through VirtualBox does not cross the hub, so hub rules do not cover it.
- Disable SSH password login and confirm it (planned, not verified).
- Document key replacement and recovery from a bad firewall change.
