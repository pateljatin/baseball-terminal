# windows-smoke.ps1 - runs windows-setup.ps1 as a new user would, then opens new shells
# Changes the PowerShell profile and user settings, so run it only on a throwaway machine.

$ErrorActionPreference = "Continue"
$repo = Split-Path $PSScriptRoot
$failed = $false

# A new window reads PATH and TEAM from the registry, not from this session
function Update-SessionEnv {
  $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
  $env:TEAM = [Environment]::GetEnvironmentVariable("TEAM", "User")
}

function Test-Output {
  param([string]$Label, [string]$Want, [string]$Output)
  if ($Output -match $Want -and $Output -notmatch "is not recognized|CommandNotFoundException|ParserError|WARNING:|cannot be loaded") {
    Write-Host "PASS  $Label"
  } else {
    Write-Host "FAIL  $Label"
    Write-Host $Output
    $script:failed = $true
  }
}

Set-ExecutionPolicy -Scope CurrentUser RemoteSigned -Force -ErrorAction SilentlyContinue

$first = powershell.exe -NoLogo -NoProfile -File "$repo\setup\windows-setup.ps1" 2>&1 | Out-String
Write-Host $first
Test-Output "first setup run finishes cleanly" "Setup complete" $first

Update-SessionEnv
$shell = powershell.exe -NoLogo -Command "List-Themes" 2>&1 | Out-String
Test-Output "new window loads a theme" "Theme: " $shell
Test-Output "new window lists themes" "mariners-steelheads" $shell

$second = powershell.exe -NoLogo -NoProfile -File "$repo\setup\windows-setup.ps1" 2>&1 | Out-String
Test-Output "second run finds Oh My Posh" "Oh My Posh already installed" $second
Test-Output "second run finds the font" "Cascadia Code NF already installed" $second

$lines = @(Select-String -Path (powershell.exe -NoProfile -Command '$PROFILE') -Pattern "auto-theme.ps1").Count
Test-Output "profile has one auto-theme line" "^1$" "$lines"

if ($failed) { exit 1 }
