# Installs Smart Window Tweaks into Firefox on Windows, or removes it with -Uninstall.
# Double-click install-windows.cmd or uninstall-windows.cmd, or run:
#   powershell -NoProfile -ExecutionPolicy Bypass -File install-windows.ps1 [-Uninstall] [-FirefoxDir "C:\path\to\Mozilla Firefox"]
# Firefox's own updates keep the files. Run it again after editing smartwindow-tweaks.cfg or after a fresh install.
param(
  [switch]$Uninstall,
  [string]$FirefoxDir,
  [switch]$Elevated
)
$ErrorActionPreference = 'Stop'

function Finish([int]$code) {
  if ($Elevated) { Read-Host 'Press Enter to close' | Out-Null }
  exit $code
}

function Find-Firefox {
  foreach ($root in 'HKLM:', 'HKCU:') {
    $key = "$root\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\firefox.exe"
    $exe = (Get-ItemProperty -Path $key -ErrorAction SilentlyContinue).'(default)'
    if ($exe) {
      $exe = $exe.Trim('"')
      if (Test-Path -LiteralPath $exe) { return (Split-Path -Parent $exe) }
    }
  }
  foreach ($dir in @("$env:ProgramFiles\Mozilla Firefox", "${env:ProgramFiles(x86)}\Mozilla Firefox", "$env:LOCALAPPDATA\Mozilla Firefox")) {
    if ($dir -and (Test-Path -LiteralPath (Join-Path $dir 'firefox.exe'))) { return $dir }
  }
  return $null
}

if (-not $FirefoxDir) { $FirefoxDir = Find-Firefox }
if (-not $FirefoxDir -or -not (Test-Path -LiteralPath (Join-Path $FirefoxDir 'firefox.exe'))) {
  Write-Host 'Firefox not found. Pass its folder: install-windows.cmd -FirefoxDir "C:\path\to\Mozilla Firefox"'
  Finish 1
}
if ($FirefoxDir -like '*\WindowsApps\*') {
  Write-Host 'This is the Microsoft Store version of Firefox, which cannot be changed. Install Firefox from firefox.com instead.'
  Finish 1
}

# Firefox's folder is usually under Program Files, which needs administrator rights: ask for them once.
$probe = Join-Path $FirefoxDir '.smartwindow-tweaks-write-test'
try {
  [IO.File]::WriteAllText($probe, '')
  Remove-Item -LiteralPath $probe
} catch {
  if ($Elevated) {
    Write-Host "No permission to write to $FirefoxDir."
    Finish 1
  }
  $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-FirefoxDir', "`"$FirefoxDir`"", '-Elevated')
  if ($Uninstall) { $argList += '-Uninstall' }
  Write-Host 'Asking for administrator permission to change Firefox''s folder...'
  try {
    Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList $argList -Wait
  } catch {
    Write-Host 'Administrator permission was not given; nothing was changed.'
    exit 1
  }
  exit 0
}

$pref = Join-Path $FirefoxDir 'defaults\pref\autoconfig.js'
$cfg = Join-Path $FirefoxDir 'smartwindow-tweaks.cfg'
$ours = (Test-Path -LiteralPath $pref) -and (Select-String -LiteralPath $pref -Pattern 'smartwindow-tweaks.cfg' -SimpleMatch -Quiet)

if ($Uninstall) {
  if ($ours) { Remove-Item -LiteralPath $pref }
  if (Test-Path -LiteralPath $cfg) { Remove-Item -LiteralPath $cfg }
  Write-Host "Removed from $FirefoxDir."
} else {
  if ((Test-Path -LiteralPath $pref) -and -not $ours) {
    Write-Host "$pref already loads another AutoConfig script; nothing was changed. See ""Already using AutoConfig"" in README.md."
    Finish 1
  }
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $pref) | Out-Null
  # Firefox needs Unix line endings in autoconfig.js; a Git checkout on Windows may have turned them into CRLF.
  foreach ($pair in @(@('autoconfig.js', $pref), @('smartwindow-tweaks.cfg', $cfg))) {
    $text = [IO.File]::ReadAllText((Join-Path $PSScriptRoot $pair[0])) -replace "`r`n", "`n"
    [IO.File]::WriteAllText($pair[1], $text, (New-Object Text.UTF8Encoding $false))
  }
  Write-Host "Installed in $FirefoxDir."
}
if (Get-Process -Name firefox -ErrorAction SilentlyContinue) {
  Write-Host 'Close Firefox completely (all windows) and open it again.'
}
Finish 0
