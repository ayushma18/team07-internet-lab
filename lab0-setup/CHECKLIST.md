# Lab 0 — Environment setup checklist

Goal: two Ubuntu Server VMs on this laptop with fixed host-only IPs, SSH, Docker,
and a Git repository. Self-study time ~3 hours. Check-in: week 2.

Your laptop: Intel i5-1335U (10 cores), 7.7 GB RAM, D: has ~90 GB free.
**RAM is at the 8 GB minimum — run VM2 only when a lab needs it.**
**C: is nearly full — all ISOs and VMs go on D:\intranet and internet.**

---

## A. Host (this laptop) — things Claude set up or will set up

- [x] Virtualization enabled in firmware (confirmed: a hypervisor is active — no BIOS change needed)
- [x] Git installed (2.52)
- [x] VS Code installed (1.149) — add the **Remote-SSH** extension to edit VM files
- [ ] VirtualBox 7.x installed  *(winget)*
- [ ] Wireshark installed  *(winget)*
- [ ] Thunderbird installed  *(winget)*
- [ ] draw.io desktop installed  *(winget)*
- [ ] VirtualBox default machine folder set to `D:\intranet and internet\VMs`
- [ ] Ubuntu Server 26.04 LTS ISO downloaded to D:
- [ ] Lab hostnames added to `C:\Windows\System32\drivers\etc\hosts`  (see `host-setup\hosts-lines.txt`)
- [ ] Repo folder scaffolded (this folder) + pushed to a **private** GitHub/GitLab repo

### You must do yourself (not automatable)
- [ ] **Cisco Packet Tracer 9.0.1** — sign in at netacad.com, download the Windows
      installer, install it. (Needed for Lab 7; fine to do later.)

---

## B. VM1 — ns1.team11.bct.lab

- [ ] Create VM1: 2 vCPU, 2.5 GB RAM, 30 GB disk, storage on D:
      (either the VirtualBox GUI, or run `host-setup\create-vm1.ps1`)
- [ ] Network: **Adapter 1 = NAT**, **Adapter 2 = Host-only Adapter**
- [ ] Install Ubuntu Server 26.04 — **tick "Install OpenSSH server"**
- [ ] Apply static host-only IPs: copy `host-setup\01-lab-vm1.yaml` to
      `/etc/bind/.../etc/netplan/01-lab.yaml`, then `sudo chmod 600 ...`,
      `sudo netplan try`, `sudo hostnamectl set-hostname ns1.team11.bct.lab`
- [ ] Run `host-setup\vm1-bootstrap.sh` inside VM1 (apt tools + Docker + ufw)
- [ ] Verify: `docker run --rm hello-world`, `docker compose version`, `sudo ufw status`

## C. VM2 — ns2.team11.bct.lab  (clone of VM1)

- [ ] Shut VM1 down, **take a snapshot named "Lab 0 done"**
- [ ] Clone VM1 (full clone, **generate new MAC addresses**), set RAM to 1 GB
- [ ] Apply `host-setup\01-lab-vm2.yaml` (IP .11, hostname ns2), reset machine-id
      and SSH host keys (commands are in that file's comments)

## D. Verification (Lab 0.2)

| Check | Command | Expected |
|-------|---------|----------|
| Addresses | `ip -br a` on VM1 | NAT addr + .10, .20, .30 on host-only |
| Internet from VM | `ping -c2 ubuntu.com` | replies |
| Laptop -> VMs | `ssh user@192.168.56.10` and `...11` | both log in |
| VM1 -> VM2 | `ping -c2 192.168.56.11` from VM1 | replies |
| Docker | `docker run --rm hello-world` | "Hello from Docker!" |
| Firewall | `sudo ufw status` | active, OpenSSH allowed |
| Snapshot | VirtualBox snapshot list | one named "Lab 0 done" |

## E. Deliverables
- [ ] Private repo link with README filled in (members, roll numbers, VM IP, domain)
- [ ] Screenshot of `ip -br a`, `docker compose version`, `ufw status`
      (terminal must show `hostnamectl --static` and `date`)

## Viva questions to prepare
1. Why does a server need a static IP address?
2. Difference between a virtual machine and a container?
3. What does `netplan try` do that `netplan apply` does not?
4. Why must SSH be allowed before enabling the firewall?
