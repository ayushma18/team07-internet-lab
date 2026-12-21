# hyperv-off.ps1 — frees VT-x for VirtualBox by turning OFF the Windows hypervisor
# AND Virtualization-Based Security / Memory Integrity (which otherwise forces the
# hypervisor on). Self-elevates (one UAC prompt). Takes effect after a RESTART.
# NOTE: this pauses WSL2 and lowers Core Isolation until you run hyperv-on.ps1 + restart.
$id=[Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if(-not $id.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){
  Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
  exit
}
$log="D:\intranet and internet\host-setup\hyperv-status.txt"
Set-Content -Path $log -Value ("hyperv-off (full) run $(Get-Date)") -Encoding utf8

# 1) Hypervisor off at boot
Add-Content $log (bcdedit /set hypervisorlaunchtype off 2>&1)

# 2) Disable VBS
New-Item -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard' -Force | Out-Null
Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard' -Name 'EnableVirtualizationBasedSecurity' -Type DWord -Value 0

# 3) Disable Memory Integrity (HVCI)
New-Item -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' -Force | Out-Null
Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' -Name 'Enabled' -Type DWord -Value 0

# 4) Disable Credential Guard
New-Item -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -Force | Out-Null
Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -Name 'LsaCfgFlags' -Type DWord -Value 0

Add-Content $log "VBS + Memory Integrity + Credential Guard disabled. Restart required."
