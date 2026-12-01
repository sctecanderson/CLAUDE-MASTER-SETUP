# Shared helpers. Windows PowerShell 5.1 compatible. ASCII only.
$ErrorActionPreference = 'Stop'

$script:RepoRoot   = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$script:ClaudeHome = Join-Path $env:USERPROFILE '.claude'
$script:BackupRoot = Join-Path $env:USERPROFILE '.claude-backups'
$script:RtkConfig  = Join-Path $env:APPDATA 'rtk'

function Import-Manifest {
  Get-Content -Raw -Encoding UTF8 (Join-Path $script:RepoRoot 'manifest.json') | ConvertFrom-Json
}

function Import-SetupProfile([string]$Name) {
  $p = Join-Path $script:RepoRoot "profiles\$Name.json"
  if (-not (Test-Path $p)) { throw "Profile not found: $Name" }
  Get-Content -Raw -Encoding UTF8 $p | ConvertFrom-Json
}

function Update-SessionPath {
  $env:PATH = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
}

function Write-Utf8NoBom([string]$Path, [string]$Text) {
  [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding($false)))
}

function Write-Step([string]$Msg) { Write-Host "==> $Msg" }

$script:SkillMarker = '.cms-managed'
$script:AgentMarker = '<!-- managed by CLAUDE-MASTER-SETUP -->'
$script:ManagedConfigHeader = '# Managed by CLAUDE-MASTER-SETUP'

function Assert-Command([string]$Name, [string]$Hint) {
  if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) { throw "$Name not found on PATH. $Hint" }
}

# First dotted version number printed by '<cmd> <args>' (e.g. 'git version 2.56.1.windows.1' -> 2.56.1). $null if absent.
function Get-CommandVersion([string]$Command, [string]$VersionArgs = '--version') {
  if (-not (Get-Command $Command -ErrorAction SilentlyContinue)) { return $null }
  try { $out = (& $Command $VersionArgs.Split(' ') 2>&1 | Select-Object -First 3 | Out-String) } catch { return $null }
  $mt = [regex]::Match($out, '\d+\.\d+(\.\d+)?')
  if ($mt.Success) { return $mt.Value } else { return $null }
}

function Test-MinVersion([string]$Have, [string]$Min) {
  if (-not $Have) { return $false }
  try { return ([version]($Have + '.0' * (2 - ([regex]::Matches($Have,'\.')).Count))) -ge ([version]($Min + '.0' * (2 - ([regex]::Matches($Min,'\.')).Count))) } catch { return $false }
}

# Tree hash of a folder (same algorithm as lib\vendor.mjs; CRLF-insensitive for text files).
function Get-TreeHash([string]$Dir) {
  $h = & node (Join-Path $script:RepoRoot 'installer\lib\vendor.mjs') hash $Dir
  if ($LASTEXITCODE -ne 0) { return $null }
  "$h".Trim()
}

# Append a folder to the persistent user PATH (no admin) and to this session.
function Add-UserPath([string]$Dir) {
  $user = [Environment]::GetEnvironmentVariable('Path','User'); if (-not $user) { $user = '' }
  if (($user.Split(';') | Where-Object { $_.TrimEnd('\') -ieq $Dir.TrimEnd('\') }).Count -eq 0) {
    [Environment]::SetEnvironmentVariable('Path', ($user.TrimEnd(';') + ';' + $Dir).TrimStart(';'), 'User')
    Write-Host "  path    added to user PATH: $Dir"
  }
  Update-SessionPath
}

# True when the installed skill folder belongs to this setup: has the marker, or its SKILL.md equals the repo copy.
function Test-SkillManaged([string]$Name) {
  $to = Join-Path $script:ClaudeHome "skills\$Name"
  if (-not (Test-Path $to)) { return $false }
  if (Test-Path (Join-Path $to $script:SkillMarker)) { return $true }
  $a = Join-Path $to 'SKILL.md'; $b = Join-Path $script:RepoRoot "claude\skills\$Name\SKILL.md"
  if ((Test-Path $a) -and (Test-Path $b)) { return ((Get-FileHash $a).Hash -eq (Get-FileHash $b).Hash) }
  return $false
}

# True when the installed subagent file belongs to this setup: carries the marker, or equals the repo copy.
function Test-AgentManaged([string]$Name) {
  $to = Join-Path $script:ClaudeHome "agents\$Name.md"
  if (-not (Test-Path $to)) { return $false }
  if ((Get-Content -Raw -Encoding UTF8 $to).Contains($script:AgentMarker)) { return $true }
  $from = Join-Path $script:RepoRoot "claude\agents\$Name.md"
  if (Test-Path $from) { return ((Get-FileHash $to).Hash -eq (Get-FileHash $from).Hash) }
  return $false
}

# Files and folders that the setup touches. Skills come from the manifest. Used by backup and rollback.
function Get-ManagedItems {
  $items = @(
    @{ Key='settings.json';    Path=(Join-Path $script:ClaudeHome 'settings.json') },
    @{ Key='CLAUDE.md';        Path=(Join-Path $script:ClaudeHome 'CLAUDE.md') },
    @{ Key='RTK.md';           Path=(Join-Path $script:ClaudeHome 'RTK.md') },
    @{ Key='rtk\filters.toml'; Path=(Join-Path $script:RtkConfig 'filters.toml') },
    @{ Key='watch\.env';       Path=(Join-Path $env:USERPROFILE '.config\watch\.env') }
  )
  $mf = Import-Manifest
  $names = @($mf.claude.skills | ForEach-Object { $_.name })
  if ($mf.claude.removed) { $names += @($mf.claude.removed.PSObject.Properties.Name) }   # retired skills are backed up too
  foreach ($n in ($names | Select-Object -Unique)) {
    $items += @{ Key="skills\$n"; Path=(Join-Path $script:ClaudeHome "skills\$n") }
  }
  foreach ($a in @($mf.claude.agents)) {
    if ($a) { $items += @{ Key="agents\$($a.name).md"; Path=(Join-Path $script:ClaudeHome "agents\$($a.name).md") } }
  }
  $items
}
