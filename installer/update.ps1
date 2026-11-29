<#
.SYNOPSIS  Controlled update: re-apply repo configuration (CLAUDE.md block, skills, plugin) and,
           optionally, upgrade winget packages listed in the manifest. Backs up first (via install.ps1).
.EXAMPLE   powershell -ExecutionPolicy Bypass -File installer\update.ps1 -Profile home            # config only
.EXAMPLE   powershell -ExecutionPolicy Bypass -File installer\update.ps1 -Profile home -Packages  # + winget upgrade
.NOTES     Plugins are never updated from the internet here. To move Watch to a new upstream commit:
           node installer\lib\vendor.mjs fetch bradautomates/claude-video <commit> <dir> claude\plugins\claude-video\<dir>
           (for .claude-plugin, hooks, skills/watch), review 'git diff', update version/auditedCommit/treeSha256
           in manifest.json, then run this script: the plugin is reinstalled from the local marketplace.
#>
[CmdletBinding()]
param(
  [ValidateSet('home','work')][Alias('Profile')][string]$ProfileName = 'home',
  [switch]$Packages,
  [switch]$DryRun
)
. (Join-Path $PSScriptRoot 'lib\common.ps1')
$m = Import-Manifest; $p = Import-SetupProfile $ProfileName
Update-SessionPath

if ($Packages) {
  Assert-Command 'winget' 'Install "App Installer" from the Microsoft Store.'
  foreach ($pkg in $m.packages) {
    if ($p.groups -notcontains $pkg.group) { continue }
    if (-not (Get-Command $pkg.command -ErrorAction SilentlyContinue)) { continue }   # install.ps1 handles missing ones
    $id = $pkg.id
    if ($pkg.scope -eq 'machine' -and -not $p.allowMachineScope -and $pkg.userAlternative) { $id = $pkg.userAlternative.id }
    $a = @('upgrade','--id',$id,'--exact','--source','winget','--silent','--accept-package-agreements','--accept-source-agreements','--disable-interactivity')
    if ($DryRun) { Write-Host "  would   winget $($a -join ' ')"; continue }
    Write-Step "winget upgrade $id"
    & winget @a | Out-Null
    Write-Host "          exit $LASTEXITCODE (non-zero also means 'no upgrade available' or 'not installed by winget')"
  }
}

# Reinstall the plugin only when the installed copy differs from the audited, pinned files.
foreach ($pl in @($m.claude.plugins | Where-Object { $p.plugins -contains $_.name })) {
  $ipf = Join-Path $script:ClaudeHome 'plugins\installed_plugins.json'
  $ip = $null
  if (Test-Path $ipf) {
    $j = Get-Content -Raw -Encoding UTF8 $ipf | ConvertFrom-Json
    $e = $j.plugins.PSObject.Properties | Where-Object { $_.Name -eq $pl.id } | Select-Object -First 1
    if ($e) { $ip = @($e.Value)[0] }
  }
  if ($ip -and (Get-TreeHash $ip.installPath) -eq $pl.treeSha256) { Write-Host "  ok      plugin $($pl.id) matches audited files"; continue }
  Write-Step "plugin $($pl.id): installed copy differs from audited files -> reinstall from local marketplace"
  if (-not $DryRun -and $ip) { & claude plugin uninstall $pl.id; & claude plugin marketplace remove $pl.id.Split('@')[1] }
}

$args2 = @('-ExecutionPolicy','Bypass','-File',(Join-Path $PSScriptRoot 'install.ps1'),'-Profile',$ProfileName,'-SkipPackages')
if ($DryRun) { $args2 += '-DryRun' }
& powershell -NoProfile @args2
exit $LASTEXITCODE
