# team07-internet-lab

Internet and Intranet Laboratory (BCT, IOE Pulchowk Campus) — group repository.
All lab configs and reports live here. One repository per group (keep it **private**).

## Group members

| Name | Roll number | Role |
|------|-------------|------|
| Anuj Paudel | PUL079BCT019 | Member |
| Ashish Pandey | PUL079BCT023 | Member |
| Ayushma Pudasaini | PUL079BCT030 | Member |

## Lab environment

| Item | Value |
|------|-------|
| Lab domain | `team07.bct.lab` |
| Second mail domain | `team07b.bct.lab` |
| Host-only network | `192.168.56.0/24` + `2001:db8:56::/64` |
| VM1 `ns1.team07.bct.lab` | `192.168.56.10` (+ `.20` web, `.30` mail) / `2001:db8:56::10` |
| VM2 `ns2.team07.bct.lab` | `192.168.56.11` / `2001:db8:56::11` |
| Laptop (host) | `192.168.56.1` / `2001:db8:56::1` |
| Server OS | Ubuntu Server 26.04 LTS |
| Hypervisor | VirtualBox 7.x |

## Layout

```
lab0-setup/   environment setup (this lab) — CHECKLIST.md
lab1-dns/     BIND9 authoritative DNS
lab2-web/     Nginx + PHP-FPM + MariaDB project website
lab3-docker/  AJAX, REST API, Docker hosting
lab4-mail/    Postfix + Dovecot + OpenDKIM
lab5-cms/     CMS intranet portal
lab6-proxy/   Squid / Nginx reverse proxy + load balancing
lab7-pt/      intranet design in Cisco Packet Tracer
lab8-design/  network design, BoQ, cost estimate
host-setup/   netplan + hosts + in-VM bootstrap used in Lab 0
VMs/          VirtualBox machine storage (gitignored — do not commit)
```

## Rules (from the manual)

- Work only on your own VMs and the host-only network. Never scan networks you do not own.
- Never commit real passwords, API keys or `.env` files — commit `.env.example` instead.
- Commit to Git as you work (no single upload at the end).
- Every screenshot must show a terminal with `hostnamectl --static` and `date` visible.
