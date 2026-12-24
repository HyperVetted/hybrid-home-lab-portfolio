# Roadmap

| Phase | Scope | Status | What is left |
| --- | --- | --- | --- |
| 1 | Architecture and design | Complete | |
| 2 | Azure infrastructure with Terraform | Complete | |
| 3 | Linux hub: forwarding and firewall | Build complete | |
| 4 | WireGuard and routing | In progress | Compare public IP to confirm split tunnel; remove public SSH; confirm key protection on every device |
| 5 | Windows host and Linux VM workloads | In progress | Harden the Linux VM; confirm SSH password login is disabled; storage, startup behavior, backup and recovery |
| 6 | cloud-init bootstrap and Terraform cleanup | Not started | Automate hub setup; add outputs; test a clean rebuild |
| 7 | Ansible configuration management | Planned | Inventory, playbooks, idempotency checks |
| 8 | Extensions: monitoring, CI for Terraform, more segmentation | Optional | |

Test evidence is in [docs/validation.md](docs/validation.md).
