# Lab 1 — DNS Server (BIND9) — Step‑by‑Step Guide (team07)

**Goal:** Make VM1 (`ns1`, 192.168.56.10) the *primary* authoritative DNS server for
`team07.bct.lab`, with forward + reverse zones, tested using `dig`.
VM2 (secondary) is only needed at Step 7 — ask Claude to clone it then.

Everything below is typed **inside VM1**. Edit files with `sudo nano <file>`
(save = Ctrl+O then Enter, exit = Ctrl+X).

---

## Step 0 — Connect to VM1
From a Windows PowerShell/terminal:
```
ssh ayushma@192.168.56.10
```
Password: `<your lab password>`. (Or use the VirtualBox VM window and log in there.)

Check you're on the right machine:
```
hostnamectl           # should say ns1.team07.bct.lab
ip -br a              # enp0s8 should show .10 .20 .30
```

---

## Step 1 — Install BIND9 + tools
```
sudo apt update
sudo apt install -y bind9 bind9-utils bind9-dnsutils
sudo systemctl enable --now named
```
*What this is:* BIND9 is the DNS server software; `named` is its running service.

---

## Step 2 — Options file: recursion + forwarders
Edit:
```
sudo nano /etc/bind/named.conf.options
```
Make the file contain:
```
acl lab { 192.168.56.0/24; 2001:db8:56::/64; localhost; };
options {
    directory "/var/cache/bind";
    recursion yes;
    allow-recursion { lab; };
    allow-query { any; };
    forwarders { 1.1.1.1; 8.8.8.8; };
    dnssec-validation auto;
    listen-on { any; };
    listen-on-v6 { any; };
};
```
*What this is:* `acl lab` = your trusted network. Recursion (looking up outside names)
is allowed only for the lab; forwarders are the public DNS used for names you don't own.

---

## Step 3 — Declare your zones
Edit:
```
sudo nano /etc/bind/named.conf.local
```
Add:
```
zone "team07.bct.lab" {
    type primary;
    file "/etc/bind/zones/db.team07.bct.lab";
    allow-transfer { 192.168.56.11; };
    also-notify { 192.168.56.11; };
};
zone "56.168.192.in-addr.arpa" {
    type primary;
    file "/etc/bind/zones/db.192.168.56";
    allow-transfer { 192.168.56.11; };
};
zone "0.0.0.0.6.5.0.0.8.b.d.0.1.0.0.2.ip6.arpa" {   # 2001:db8:56::/64
    type primary;
    file "/etc/bind/zones/db.2001.db8.56";
    allow-transfer { 192.168.56.11; };
};
```
*What this is:* three zones — forward (names→IP), IPv4 reverse, IPv6 reverse.
`allow-transfer`/`also-notify` 192.168.56.11 = your future secondary (VM2).

Create the zones folder:
```
sudo mkdir -p /etc/bind/zones
```

---

## Step 4 — Forward zone (names → addresses)
```
sudo nano /etc/bind/zones/db.team07.bct.lab
```
```
$TTL 3600
@   IN  SOA ns1.team07.bct.lab. admin.team07.bct.lab. (
        2026121401 ; serial  (YYYYMMDDnn — raise this after EVERY edit)
        3600       ; refresh
        900        ; retry
        1209600    ; expire
        300 )      ; negative-cache TTL
    IN  NS   ns1.team07.bct.lab.
    IN  NS   ns2.team07.bct.lab.
    IN  MX   10 mail.team07.bct.lab.
    IN  TXT  "v=spf1 mx -all"
ns1  IN  A     192.168.56.10
ns2  IN  A     192.168.56.11
web  IN  A     192.168.56.20
www  IN  CNAME web
mail IN  A     192.168.56.30
ns1  IN  AAAA  2001:db8:56::10
ns2  IN  AAAA  2001:db8:56::11
web  IN  AAAA  2001:db8:56::20
mail IN  AAAA  2001:db8:56::30
```
*The serial is the most important habit:* every time you change a zone, bump the serial,
or the secondary won't pick up changes.

---

## Step 5 — Reverse zones (addresses → names)

### IPv4 reverse
```
sudo nano /etc/bind/zones/db.192.168.56
```
```
$TTL 3600
@   IN  SOA ns1.team07.bct.lab. admin.team07.bct.lab. (
        2026121401 3600 900 1209600 300 )
    IN  NS   ns1.team07.bct.lab.
    IN  NS   ns2.team07.bct.lab.
10  IN  PTR  ns1.team07.bct.lab.
11  IN  PTR  ns2.team07.bct.lab.
20  IN  PTR  web.team07.bct.lab.
30  IN  PTR  mail.team07.bct.lab.
```

### IPv6 reverse
```
sudo nano /etc/bind/zones/db.2001.db8.56
```
```
$TTL 3600
@   IN  SOA ns1.team07.bct.lab. admin.team07.bct.lab. (
        2026121401 3600 900 1209600 300 )
    IN  NS   ns1.team07.bct.lab.
    IN  NS   ns2.team07.bct.lab.
0.1.0.0.0.0.0.0.0.0.0.0.0.0.0.0  IN  PTR  ns1.team07.bct.lab.   ; ::10
1.1.0.0.0.0.0.0.0.0.0.0.0.0.0.0  IN  PTR  ns2.team07.bct.lab.   ; ::11
0.2.0.0.0.0.0.0.0.0.0.0.0.0.0.0  IN  PTR  web.team07.bct.lab.   ; ::20
0.3.0.0.0.0.0.0.0.0.0.0.0.0.0.0  IN  PTR  mail.team07.bct.lab.  ; ::30
```
*IPv6 reverse = each hex digit of the address written backwards, one per label.*

---

## Step 6 — Check, reload, open firewall
```
sudo named-checkconf
sudo named-checkzone team07.bct.lab /etc/bind/zones/db.team07.bct.lab
sudo named-checkzone 56.168.192.in-addr.arpa /etc/bind/zones/db.192.168.56
sudo named-checkzone 0.0.0.0.6.5.0.0.8.b.d.0.1.0.0.2.ip6.arpa /etc/bind/zones/db.2001.db8.56
sudo rndc reload
sudo ufw allow 53
```
Every `named-checkzone` should print `OK`. Fix any error it reports before reloading.

---

## Step 7 — Secondary server (VM2) — DO THIS LAST
**Tell Claude: "clone VM2 now."** Then on VM2 (192.168.56.11):
```
sudo apt install -y bind9 bind9-utils bind9-dnsutils
sudo nano /etc/bind/named.conf.local
```
Add (secondary versions):
```
zone "team07.bct.lab" {
    type secondary;
    primaries { 192.168.56.10; };
    file "/var/cache/bind/db.team07.bct.lab";
};
zone "56.168.192.in-addr.arpa" {
    type secondary;
    primaries { 192.168.56.10; };
    file "/var/cache/bind/db.192.168.56";
};
```
```
sudo rndc reload
sudo journalctl -u named -e        # look for "transfer ... completed"
```

---

## Verification (run from VM1)
```
dig @192.168.56.10 www.team07.bct.lab          # CNAME web -> A 192.168.56.20
dig @192.168.56.10 team07.bct.lab MX +short     # 10 mail.team07.bct.lab.
dig @192.168.56.10 -x 192.168.56.30 +short      # mail.team07.bct.lab.
dig @192.168.56.10 www.team07.bct.lab AAAA +short
dig @2001:db8:56::10 -x 2001:db8:56::30 +short   # query over IPv6
dig @192.168.56.11 team07.bct.lab SOA +short     # (after VM2) same serial as primary
```

## Deliverables (put in lab1-dns/)
- `named.conf.local`, all three zone files
- the `dig` outputs above (save them to a text file)
- one paragraph: what happens if you change a record but forget to raise the serial

**Answer to that paragraph (understand it):** secondaries compare the SOA serial; if you
don't raise it, they think nothing changed and keep serving the old data, and cached
answers also stay stale until their TTL expires — so your edit silently has no effect.
