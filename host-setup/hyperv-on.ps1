# hyperv-on.ps1 — turns the Windows hypervisor back ON (restores WSL2).
# Self-elevates (one UAC prompt). Takes effect after a RESTART.
# Run this when you want WSL2 back; VirtualBox VMs will be slow again until you run hyperv-off.ps1.
$id=[Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if(-not $id.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){
  Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
  exit
}
$log="D:\intranet and internet\host-setup\hyperv-status.txt"
$r = bcdedit /set hypervisorlaunchtype auto 2>&1
Set-Content -Path $log -Value ("hyperv-on run $(Get-Date)") -Encoding utf8
Add-Content -Path $log -Value $r
Add-Content -Path $log -Value ("Restart required for this to take effect.")
