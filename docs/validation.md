# Validation

Tests run on 2026-12-20 and 2026-12-23. "Reported" means a person observed the result and the command output was not captured.

## Results

| Test | Result | Evidence and limits |
| --- | --- | --- |
| Infrastructure matches Terraform | Pass | `terraform plan` showed no changes (2026-12-12) |
| MacBook handshake with hub | Pass | Recent handshake, traffic both ways |
| MacBook to hub and to Windows host | Pass | Ping 4/4 each, about 40 ms and 72 ms |
| MacBook file share on Windows host (SMB) | Pass | Share opened (reported); connection on port 445 seen on the host |
| MacBook SSH to Windows host | Pass | Connection on port 22 seen on the host; login reported |
| MacBook ping and SSH to Linux VM | Pass | Ping output captured; login reported |
| Linux VM to MacBook and to Windows host blocked | Pass | 100% ping loss. Hub drop counters not read, so an endpoint firewall is not ruled out |
| Windows host to Linux VM blocked | Pass | Route confirmed through the tunnel; 100% ping loss. Same limit |
| RDP (TCP 3389) to Windows host | Pass (blocked) | Timed out |
| NSG limited to named addresses | Pass | Two allow rules, neither open to any source |
| Split tunnel | Partial | Route to an internet address avoids the tunnel on MacBook and Windows host; public IPs not compared |
| Hub reboot | Pass | All three peers re-handshook and forward rules reloaded |
| Linux VM reboot | Pass | SSH over the VPN worked afterwards (reported) |
| Windows host reboot | Not tested | Tunnel service is set to start automatically |
| Public SSH removed | Not done | |
| Rebuild from a clean checkout | Not tested | |

## Repeating the core checks

From the MacBook, with the hub running and the tunnel up:

```text
sudo wg show                        # recent handshake
ping -c 4 10.99.0.1                 # hub
ping -c 4 10.99.0.4                 # Windows host
route -n get 1.1.1.1                # must not use the tunnel interface
nc -vz -w 3 10.99.0.4 3389          # must fail
```
