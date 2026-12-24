# Network Design

```text
MacBook        10.99.0.2 ──┐
ASUS Linux VM  10.99.0.3 ──┼── WireGuard ──> Azure hub 10.99.0.1 (public IP, UDP 51820)
ASUS Windows   10.99.0.4 ──┘
```

Each peer dials out to the hub, so no home-router port forwarding is needed.

## Addressing

| Segment | Address |
| --- | --- |
| Azure VNet | `10.50.0.0/16` |
| Hub subnet | `10.50.1.0/24` |
| Hub private IP (`eth0`, static) | `10.50.1.4` |
| WireGuard overlay | `10.99.0.0/24` |
| Hub `wg0` | `10.99.0.1` |
| MacBook | `10.99.0.2` |
| ASUS Linux VM | `10.99.0.3` |
| ASUS Windows host | `10.99.0.4` |

The Azure and overlay ranges were checked against the home LAN (`192.168.1.0/24`), WSL/Hyper-V (`172.18.80.0/20`) and VirtualBox host-only (`192.168.56.0/24`) networks: no overlap.

## Packet path: MacBook to a peer

1. The MacBook routes the packet into its WireGuard interface.
2. WireGuard encrypts it and sends UDP to the hub's public IP.
3. The Azure network security group admits the packet if the source is on the allow list.
4. The hub authenticates the peer and decrypts the packet onto `wg0`.
5. Linux routing and the nftables `forward` chain decide whether it may continue.
6. WireGuard re-encrypts it for the destination peer.

## Routing rules

- Peer `AllowedIPs` cover only overlay addresses, never a default route. This is what makes the tunnel split.
- `AllowedIPs` also act as the peer's route table: an address missing from the list never enters the tunnel.
- The hub needs Linux IP forwarding. Azure UDRs and Azure NIC IP forwarding are not needed for peer-to-peer traffic.
