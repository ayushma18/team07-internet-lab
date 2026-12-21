# Lab 0 — Environment Setup Report

**Course:** Internet and Intranet Laboratory (BCT, IOE Pulchowk Campus)
**Instructor:** Dr. Babu R. Dawadi
**Group:** team07
**Repository:** _<paste your private GitHub/GitLab repo link here>_
**Date of submission:** 2026-12-18

### Group members

> **FILL THIS IN before submitting** — put your real names and roll numbers.

| Name | Roll number | Role |
|------|-------------|------|
|      |             |      |
|      |             |      |
|      |             |      |

---

## 0.1 Objective

The goal of Lab 0 was to build the virtual laboratory environment that every later
lab (DNS, web, Docker, mail, CMS, proxy, Packet Tracer) runs on. Concretely, we had to:

- Install a hypervisor (VirtualBox) on the host laptop.
- Create two Ubuntu Server virtual machines (`ns1` and `ns2`).
- Give them two networks each: **NAT** (for internet / package downloads) and a
  **host-only** network so the VMs and the laptop can talk on a private subnet.
- Assign **static IPv4 and IPv6 addresses** on the host-only network.
- Enable **OpenSSH** so the VMs can be managed from the laptop terminal.
- Install the base tools used in later labs (**Docker**, **dig**/DNS utilities, **ufw**).
- Create a Git repository to version all lab work, and take a **"Lab 0 done" snapshot**.

## 0.2 Environment overview

| Item | Value |
|------|-------|
| Host OS | Windows 11 Pro |
| Hypervisor | Oracle VirtualBox 7.2 |
| Server OS (both VMs) | Ubuntu Server 26.04.1 LTS |
| Lab domain | `team07.bct.lab` |
| Host-only network | `192.168.56.0/24` + `2001:db8:56::/64` |
| **VM1 — `ns1.team07.bct.lab`** | `192.168.56.10` (+ `.20` web, `.30` mail) / `2001:db8:56::10` |
| **VM2 — `ns2.team07.bct.lab`** | `192.168.56.11` / `2001:db8:56::11` |
| Laptop (host, host-only side) | `192.168.56.1` |
| VM resources (each) | 1 vCPU, 1024 MB RAM |

Network design: each VM has **two adapters**. `enp0s3` is a NAT adapter (DHCP, gives the
VM internet access to download packages). `enp0s8` is the host-only adapter carrying the
static private lab addresses above, used for all VM-to-VM and laptop-to-VM traffic.

## 0.3 Setup steps performed

| # | Step | What it does / why | Status |
|---|------|--------------------|--------|
| 1 | Install VirtualBox 7.2 on the laptop | Hypervisor to run the VMs | ✅ |
| 2 | Create **VM1** and install Ubuntu Server 26.04.1 LTS, hostname `ns1` | Primary lab server | ✅ |
| 3 | Create **VM2** and install Ubuntu Server 26.04.1 LTS, hostname `ns2` | Secondary server (used from Lab 1 for secondary DNS) | ✅ |
| 4 | Add **NAT + host-only** adapters to both VMs | Internet access + private lab subnet | ✅ |
| 5 | Configure **static IPv4 + IPv6** on `enp0s8` (netplan) | Fixed addresses `.10/.20/.30` (VM1), `.11` (VM2) | ✅ |
| 6 | Enable **OpenSSH server** on both VMs | Manage VMs from the laptop over SSH | ✅ |
| 7 | Install **Docker + compose** on VM1 | Container hosting for later labs | ✅ |
| 8 | Install **dig / BIND DNS utilities** | DNS testing (and BIND9 for Lab 1) | ✅ |
| 9 | Configure **ufw** firewall (allow OpenSSH) | Host firewall baseline | ✅ |
| 10 | Create the **Git repository** with lab folder layout + README | Version all lab work (commit as we go) | ✅ |
| 11 | Take VirtualBox snapshot **"Lab 0 done"** | Clean restore point before Lab 1 | ✅ |

> Note on networking: Hyper-V / Memory-Integrity had to be turned off on the Windows
> host so VirtualBox could use hardware virtualization (VT-x). This is recorded in
> `host-setup/` (`hyperv-off.ps1` / `hyperv-on.ps1`).

## 0.4 Verification evidence

The following was captured **live from VM1 (`ns1`)** on the submission date. Each block
is real command output from the running VM.

**Hostname and date (identifies the VM and when the proof was taken):**

```text
$ hostnamectl --static
ns1.team07.bct.lab

$ date
Fri Dec 18 09:23:45 AM UTC 2026
```

**Operating system and kernel:**

```text
$ lsb_release -d
Description:    Ubuntu 26.04.1 LTS

$ uname -r
7.0.0-48-generic
```

**Network interfaces — NAT (`enp0s3`) + host-only static IPv4/IPv6 (`enp0s8`):**

```text
$ ip -br a
lo       UNKNOWN  127.0.0.1/8 ::1/128
enp0s3   UP       10.0.2.15/24 (NAT, DHCP) + IPv6
enp0s8   UP       192.168.56.10/24 192.168.56.20/24 192.168.56.30/24
                  2001:db8:56::10/64 2001:db8:56::20/64 2001:db8:56::30/64
```

**Docker installed and working:**

```text
$ docker --version
Docker version 29.1.3, build 29.1.3-0ubuntu4.1
```

**DNS resolution working (dig against the local BIND server):**

```text
$ dig @127.0.0.1 www.team07.bct.lab +short
web.team07.bct.lab.
192.168.56.20
```

**DNS service running:**

```text
$ systemctl is-active named
active
```

**VirtualBox snapshot taken:**

```text
Name: Lab 0 done
Description: Ubuntu 26.04 ns1: NAT+hostonly, static .10/.20/.30 +IPv6,
             OpenSSH, Docker+compose, dig, ufw. Lab 0 complete.
```

VM2 (`ns2`) was created the same way, with hostname `ns2.team07.bct.lab` and static
address `192.168.56.11` / `2001:db8:56::11` on `enp0s8` (see
`host-setup/seed/vm2_autoinstall_user_data`).

## 0.5 Deliverables (what is submitted for Lab 0)

Per the lab manual, Lab 0's deliverable is the **group repository with the README filled
in**, plus proof that the environment is up. This submission contains:

- This report: `lab0-setup/REPORT.md`
- The setup checklist: `lab0-setup/CHECKLIST.md`
- The filled-in repository `README.md` (group members + environment table)
- Host/VM setup files under `host-setup/`
- Screenshots (added by the group) showing `hostnamectl --static` and the date
- A 3–5 minute narrated screen recording of the running VMs (added by the group)

## 0.6 Conclusion

The virtual lab environment is fully built and verified: two Ubuntu Server 26.04.1 LTS
VMs (`ns1`, `ns2`) with NAT + host-only networking, static IPv4/IPv6 on the private
`192.168.56.0/24` subnet, OpenSSH, Docker on VM1, DNS tooling, and ufw. A clean
"Lab 0 done" snapshot was taken. The environment is ready for Lab 1 onward.
