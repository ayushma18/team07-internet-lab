# create-vm1.ps1 — optional helper. Creates the VM1 *shell* in VirtualBox with
# the correct CPU/RAM/disk and NAT + host-only adapters, with all storage on D:.
# You still install Ubuntu yourself from the VM window (the ISO is attached).
#
# Run in PowerShell AFTER VirtualBox is installed and the Ubuntu ISO is on D:.
#   1. Edit $IsoPath below to your downloaded ISO.
#   2. Right-click this file in Explorer -> "Run with PowerShell"  (or run it in a terminal).

$ErrorActionPreference = "Stop"
$VBox   = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$VmDir  = "D:\intranet and internet\VMs"
$VmName = "VM1-ns1"
$IsoPath = "D:\intranet and internet\ubuntu-26.04.1-live-server-amd64.iso"   # <-- edit to match your ISO

if (-not (Test-Path $VBox))   { throw "VBoxManage not found. Install VirtualBox first." }
if (-not (Test-Path $IsoPath)){ throw "ISO not found at $IsoPath. Edit `$IsoPath in this script." }

# Keep ALL VM storage on D:
& $VBox setproperty machinefolder $VmDir

# Ensure a host-only adapter exists (the 192.168.56.0/24 lab network)
$hostonly = (& $VBox list hostonlyifs)
if (-not $hostonly) { & $VBox hostonlyif create }
$ifName = ((& $VBox list hostonlyifs | Select-String '^Name:').Line -replace 'Name:\s*','').Trim() | Select-Object -First 1
& $VBox hostonlyif ipconfig "$ifName" --ip 192.168.56.1 --netmask 255.255.255.0

# Create and register the VM
& $VBox createvm --name $VmName --ostype Ubuntu_64 --register --basefolder $VmDir
& $VBox modifyvm $VmName --memory 2560 --cpus 2 --ioapic on --pae off --rtcuseutc on
& $VBox modifyvm $VmName --nic1 nat --nictype1 virtio
& $VBox modifyvm $VmName --nic2 hostonly --hostonlyadapter2 "$ifName" --nictype2 virtio

# 30 GB dynamic disk on D:
$disk = Join-Path $VmDir "$VmName\$VmName.vdi"
& $VBox createmedium disk --filename $disk --size 30720 --format VDI
& $VBox storagectl $VmName --name "SATA" --add sata --controller IntelAhci --portcount 2
& $VBox storageattach $VmName --storagectl "SATA" --port 0 --device 0 --type hdd --medium $disk
& $VBox storageattach $VmName --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium $IsoPath
& $VBox modifyvm $VmName --boot1 dvd --boot2 disk

Write-Host ""
Write-Host "VM1 created in $VmDir. Now open VirtualBox, start '$VmName', and install"
Write-Host "Ubuntu Server (select OpenSSH server). After install, apply host-setup\01-lab-vm1.yaml."
