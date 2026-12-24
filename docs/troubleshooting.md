# Troubleshooting Cases

Real faults met while building the lab.

## 1. VM deployment blocked by capacity, quota and policy

- **Problem:** The planned VM size failed to deploy, then each substitute failed for a different reason.
- **Cause:** Regional capacity restrictions (`SkuNotAvailable`), a vCPU family quota of 0, and an Azure Policy size allow-list (`RequestDisallowedByPolicy`). One substitute also could not boot a Generation 2 image.
- **Fix:** Listed the unrestricted sizes and quotas, chose `Standard_F1als_v7` with a Gen2 image, and added it to the allow-list.
- **Takeaway:** Check subscription availability, quota, policy and image generation separately. A size appearing in a list does not mean it can be deployed.

## 2. Apply failed because the subnet was missing

- **Problem:** Creating the network interface failed with "subnet not found", although Terraform state listed the subnet.
- **Cause (inferred):** Replacing the VNet had removed its child subnet in Azure.
- **Fix:** Ran a fresh plan, which refreshed state and proposed recreating the subnet with no deletions.
- **Takeaway:** State is a record, not proof that a resource exists. Re-plan after a partial apply.

## 3. Persisting the firewall without removing Azure's rules

- **Problem:** Ubuntu's default `/etc/nftables.conf` begins with `flush ruleset`, which would delete Azure's own table at boot.
- **Cause:** A global flush clears every table, not only the lab's.
- **Fix:** Replaced it with an include of the lab rules file, which flushes only its own table. Tested with a reboot.
- **Takeaway:** Scope firewall changes to your own table, and keep a second session open while applying them.

## 4. Handshake succeeds but no traffic flows

- **Problem:** A new Windows peer showed a handshake but pings failed.
- **Cause:** A typo in the hub's `AllowedIPs`, and then a tunnel address that was not applied on Windows (the adapter had `169.254.x.x`).
- **Fix:** Corrected both and confirmed with `tcpdump` on `wg0`.
- **Takeaway:** A handshake proves keys and endpoint only. Check `AllowedIPs` and interface addresses too.

## 5. Forwarding works but the target never replies

- **Problem:** Pings from the MacBook to the Windows host timed out after hub forward rules were added.
- **Cause:** Windows Firewall blocks ICMP echo by default. `tcpdump` showed requests leaving the hub and no replies.
- **Fix:** Added an inbound ICMP rule limited to the MacBook's VPN address.
- **Takeaway:** A packet capture at the hub shows which side of the path is failing.

## 6. SSH hangs while file sharing works

- **Problem:** SSH to the Windows host hung; SMB over the same tunnel was fine and the SSH server logged nothing.
- **Cause:** The OpenSSH firewall rule covered the Private profile only, and Windows classed the tunnel as Public.
- **Fix:** Extended the rule to both profiles, still limited to the MacBook's VPN address.
- **Takeaway:** Check which network profile Windows assigns to a VPN adapter.

## 7. Traffic to a new peer never enters the tunnel

- **Problem:** The MacBook could not ping the new Linux VM, although the VM could reach the hub.
- **Cause:** The MacBook's `AllowedIPs` lacked the VM's address, so the packet left by the normal network interface.
- **Fix:** Added the address and restarted the tunnel.
- **Takeaway:** On a peer, `AllowedIPs` is also the route table. `route -n get` shows where a packet will go.

## 8. Linux guest kernel panic on VirtualBox

- **Problem:** A RHEL-compatible 10 installer panicked seconds into boot.
- **Cause (inferred):** The guest CPU did not expose AVX2, which this generation of Linux requires. VirtualBox 7.0.10 was running on the Windows hypervisor.
- **Fix:** Updated to VirtualBox 7.2.24. Two further boot panics were cleared by using one CPU and KVM paravirtualization; the graphics controller was set to VMSVGA.
- **Takeaway:** Check the CPU features the hypervisor actually passes to the guest, not only what the host supports.
