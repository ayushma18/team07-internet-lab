# add-hosts.ps1 — adds the lab hostnames to the Windows hosts file.
# Self-elevates (you'll see one UAC prompt). Safe to run twice: it skips lines
# already present. Right-click -> "Run with PowerShell", or run it in a terminal.

$ErrorActionPreference = "Stop"

# Self-elevate to Administrator
$id = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $id.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

$hosts  = "$env:windir\System32\drivers\etc\hosts"
$srcFile = Join-Path $PSScriptRoot "hosts-lines.txt"
$lines = Get-Content $srcFile | Where-Object { $_ -and ($_ -notmatch '^\s*#') }

$current = Get-Content $hosts
$added = 0
Add-Content -Path $hosts -Value ""
Add-Content -Path $hosts -Value "# --- team07 internet/intranet lab ---"
foreach ($l in $lines) {
    if ($current -notcontains $l) { Add-Content -Path $hosts -Value $l; $added++ }
}
Write-Host "Done. Added $added line(s) to $hosts"
Write-Host "Verify with:  ping ns1.team07.bct.lab   (will only reply once VM1 is up)"
pause
