# auto-theme.ps1 — Day-of-week Oh My Posh theme switcher (Windows PowerShell)
# Reads $env:TEAM to locate the correct teams/ subfolder.
# Source this in your $PROFILE to auto-switch on every new shell.

# Default team if not set
if (-not $env:TEAM) {
  $env:TEAM = "seattle-mariners"
}

# Resolve themes directory
$ThemeDir = Join-Path $PSScriptRoot "..\teams\$($env:TEAM)\themes"

# Day-of-week schedule (matches real uniform rotation)
$ThemeMap = @{
  "Monday"    = "classic"
  "Tuesday"   = "claude-inspired"
  "Wednesday" = "classic"
  "Thursday"  = "nw-green"
  "Friday"    = "city-connect"
  "Saturday"  = "claude-inspired"
  "Sunday"    = "steelheads"
}

# Find the team's theme for a role. Files are <prefix>-<role>, except claude-inspired
function Get-ThemeName {
  param([string]$Role)
  if ($Role -eq "claude-inspired") { return $Role }
  $File = Get-ChildItem $ThemeDir -Filter "*-$Role.omp.json" -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($File) { return $File.Name -replace '\.omp\.json$' }
  return "*-$Role"
}

# Select theme by day
$Today = (Get-Date).DayOfWeek.ToString()
$ThemeName = Get-ThemeName $ThemeMap[$Today]
$ThemePath = Join-Path $ThemeDir "$ThemeName.omp.json"

# Apply the theme
if (Test-Path $ThemePath) {
  oh-my-posh init pwsh --config $ThemePath | Invoke-Expression
  Write-Host "Theme: $ThemeName ($Today)" -ForegroundColor DarkCyan
} else {
  Write-Warning "Theme not found: $ThemePath"
}

# Manual override function
function Set-Theme {
  param([string]$Name)
  $Override = Join-Path $ThemeDir "$Name.omp.json"
  if (Test-Path $Override) {
    oh-my-posh init pwsh --config $Override | Invoke-Expression
    Write-Host "Theme switched to: $Name" -ForegroundColor DarkCyan
  } else {
    Write-Warning "No theme named '$Name' in $ThemeDir"
  }
}

# List all available themes with visual preview info
function List-Themes {
  Write-Host ""
  Write-Host "  baseball-terminal — $env:TEAM themes" -ForegroundColor Cyan
  Write-Host "  ─────────────────────────────────────────────────────────────" -ForegroundColor DarkGray
  Write-Host "  Name                               Day       Uniform" -ForegroundColor DarkGray
  Write-Host "  ─────────────────────────────────────────────────────────────" -ForegroundColor DarkGray
  $Rows = @(
    @("claude-inspired", "Tue+Sat", "Claude collab"),
    @("classic",         "Mon+Wed", "Home uniform"),
    @("nw-green",        "Thu",     "Alternate uniform"),
    @("city-connect",    "Fri",     "City Connect"),
    @("steelheads",      "Sun",     "Sunday throwback")
  )
  foreach ($Row in $Rows) {
    Write-Host ("  {0,-34} {1,-9} {2}" -f (Get-ThemeName $Row[0]), $Row[1], $Row[2]) -ForegroundColor Yellow
  }
  Write-Host "  ─────────────────────────────────────────────────────────────" -ForegroundColor DarkGray
  Write-Host "  Today ($((Get-Date).DayOfWeek)): $ThemeName" -ForegroundColor Green
  Write-Host ""
  Write-Host "  Usage: Set-Theme <name>   e.g. Set-Theme $(Get-ThemeName 'city-connect')" -ForegroundColor DarkGray
  Write-Host ""
}

# Tab-completion for Set-Theme — press Tab after typing Set-Theme
Register-ArgumentCompleter -CommandName Set-Theme -ParameterName Name -ScriptBlock {
  Get-ChildItem $ThemeDir -Filter "*.omp.json" |
    Select-Object -ExpandProperty BaseName |
    ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
}
