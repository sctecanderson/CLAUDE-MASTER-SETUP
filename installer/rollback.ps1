<#
.SYNOPSIS  Targeted rollback: undo only what this setup added, back to the state recorded in a backup.
.EXAMPLE   powershell -ExecutionPolicy Bypass -File installer\rollback.ps1 -DryRun            # latest backup
.EXAMPLE   powershell -ExecutionPolicy Bypass -File installer\rollback.ps1 -Backup <dir> -UninstallRtk
.NOTES     Never restores settings.json or CLAUDE.md wholesale, so personal settings, permissions, other hooks,
           other marketplaces/plugins and text outside the managed block survive. Never touches credentials
           (.credentials.json, .claude.json), RTK user filters, or skills/configs not created by this setup.
#>
[CmdletBinding()]
param([string]$Backup = 'latest', [switch]$UninstallRtk, [switch]$DryRun)
. (Join-Path $PSScriptRoot 'lib\common.ps1')
Update-SessionPath
$m = Import-Manifest

if ($Backup -eq 'latest') {
  $b = Get-ChildItem $script:BackupRoot -Directory -ErrorAction SilentlyContinue |
       Where-Object { Test-Path (Join-Path $_.FullName 'backup-index.json') } |
       Sort-Object Name | Select-Object -Last 1
  if (-not $b) { throw "No backup with backup-index.json in $script:BackupRoot" }
  $Backup = $b.FullName
}
$index = Get-Content -Raw -Encoding UTF8 (Join-Path $Backup 'backup-index.json') | ConvertFrom-Json
$existed = @{}; foreach ($e in $index) { $existed[$e.key] = [bool]$e.existed }
Write-Step "Rollback to $Backup  DryRun: $DryRun"
if (-not $DryRun) { & (Join-Path $PSScriptRoot 'backup.ps1') -Label 'pre-rollback' | Out-Null }

$savedSettings = ''
$ss = Join-Path $Backup 'settings.json'; if (Test-Path $ss) { $savedSettings = Get-Content -Raw -Encoding UTF8 $ss }
$settingsPath = Join-Path $script:ClaudeHome 'settings.json'

# 1. RTK hook: removed with the official command only if the backup did not have it.
if ($savedSettings -notmatch [regex]::Escape($m.claude.rtk.expectedHook)) {
  Write-Host '  rtk     init -g --uninstall (hook, RTK.md, @RTK.md)'
  if (-not $DryRun -and (Get-Command rtk -ErrorAction SilentlyContinue)) { & rtk @($m.claude.rtk.uninstall) | Out-Null }
}

# 2. settings.json env keys added by the setup (other keys untouched).
$unset = @()
foreach ($k in $m.claude.settingsEnv.PSObject.Properties.Name) { if ($savedSettings -notmatch ('"' + [regex]::Escape($k) + '"')) { $unset += $k } }
if ($unset.Count -gt 0) {
  Write-Host "  env     unset $($unset -join ', ')"
  if (-not $DryRun) { & node (Join-Path $PSScriptRoot 'lib\settings-env.mjs') $settingsPath unset @unset | Out-Null }
}

# 3. Plugins/marketplaces: only those absent from the backup are removed (official CLI).
foreach ($pl in @($m.claude.plugins)) {
  if ($savedSettings -notmatch [regex]::Escape($pl.id)) {
    Write-Host "  plugin  uninstall $($pl.id)"
    if (-not $DryRun) { & claude plugin uninstall $pl.id }
  }
  if ($savedSettings -notmatch ('"' + [regex]::Escape($pl.marketplaceName) + '"')) {
    Write-Host "  market  remove $($pl.marketplaceName)"
    if (-not $DryRun) { & claude plugin marketplace remove $pl.marketplaceName }
  }
}

# 4. CLAUDE.md: only the managed block is swapped for the backup's block (or removed).
$md = Join-Path $script:ClaudeHome 'CLAUDE.md'
if (Test-Path $md) {
  $begin = $m.claude.claudeMd.begin; $end = $m.claude.claudeMd.end
  $cur = Get-Content -Raw -Encoding UTF8 $md; if ($null -eq $cur) { $cur = '' }
  $old = ''
  $bmd = Join-Path $Backup 'CLAUDE.md'
  if (Test-Path $bmd) {
    $bt = Get-Content -Raw -Encoding UTF8 $bmd
    $obi = $bt.IndexOf($begin)
    if ($obi -ge 0) { $oei = $bt.IndexOf("`n", $bt.IndexOf($end, $obi)); if ($oei -lt 0) { $oei = $bt.Length - 1 }; $old = $bt.Substring($obi, $oei - $obi + 1) }
  }
  $cbi = $cur.IndexOf($begin)
  if ($cbi -ge 0) {
    $cei = $cur.IndexOf("`n", $cur.IndexOf($end, $cbi)); if ($cei -lt 0) { $cei = $cur.Length - 1 }
    $new = $cur.Substring(0, $cbi) + $old + $cur.Substring($cei + 1)
    Write-Host "  claude  CLAUDE.md managed block -> $(if ($old) { 'backup version' } else { 'removed' })"
    if (-not $DryRun) {
      if ($new.Trim().Length -eq 0 -and -not $existed['CLAUDE.md']) { Remove-Item -Force $md }
      else { Write-Utf8NoBom $md $new }
    }
  }
}

# 5. Watch config: a personal file (no setup header) is never touched.
$wcfg = Join-Path $env:USERPROFILE '.config\watch\.env'
if (Test-Path $wcfg) {
  if (-not ((Get-Content -TotalCount 1 $wcfg) -like "$($script:ManagedConfigHeader)*")) { Write-Host '  keep    watch\.env (personal config)' }
  elseif ($existed['watch\.env']) { Write-Host '  restore watch\.env'; if (-not $DryRun) { Copy-Item -Force (Join-Path $Backup 'watch\.env') $wcfg } }
  else { Write-Host '  remove  watch\.env (created by this setup)'; if (-not $DryRun) { Remove-Item -Force $wcfg } }
}

# 6. Skills: only folders created by this setup are removed or replaced by the backup copy.
$keys = @(Get-ManagedItems | Where-Object { $_.Key -like 'skills\*' } | ForEach-Object { $_.Key })
foreach ($e0 in $index) { if ($e0.key -like 'skills\*' -and $keys -notcontains $e0.key) { $keys += $e0.key } }
foreach ($k in $keys) {
  $name = $k.Substring(7); $live = Join-Path $script:ClaudeHome $k
  if ((Test-Path $live) -and -not (Test-SkillManaged $name)) { Write-Host "  keep    $k (not created by this setup)"; continue }
  if ($existed[$k]) {
    Write-Host "  restore $k"
    if (-not $DryRun) {
      if (Test-Path $live) { Remove-Item -Recurse -Force $live }
      Copy-Item -Recurse -Force (Join-Path $Backup $k) $live
    }
  } elseif (Test-Path $live) {
    Write-Host "  remove  $k (created by this setup)"
    if (-not $DryRun) { Remove-Item -Recurse -Force $live }
  }
}

# 6b. Subagents: only files created by this setup are removed or restored from the backup.
foreach ($a in @($m.claude.agents)) {
  if (-not $a) { continue }
  $k = "agents\$($a.name).md"; $live = Join-Path $script:ClaudeHome $k
  if ((Test-Path $live) -and -not (Test-AgentManaged $a.name)) { Write-Host "  keep    $k (not created by this setup)"; continue }
  if ($existed[$k]) { Write-Host "  restore $k"; if (-not $DryRun) { Copy-Item -Force (Join-Path $Backup $k) $live } }
  elseif (Test-Path $live) { Write-Host "  remove  $k (created by this setup)"; if (-not $DryRun) { Remove-Item -Force $live } }
}

# 6c. Default model: removed only if the backup had none and the value is still the one this setup writes.
if ($m.claude.settingsModel -and (Test-Path $settingsPath) -and ($savedSettings -notmatch '"model"\s*:')) {
  if ($DryRun) { Write-Host "  would   unset model '$($m.claude.settingsModel)' if unchanged" }
  else { & node (Join-Path $PSScriptRoot 'lib\settings-model.mjs') $settingsPath 'unset-if' $m.claude.settingsModel }
}

if ($UninstallRtk) {
  Write-Host '  winget uninstall rtk-ai.rtk'
  if (-not $DryRun) { & winget uninstall --id rtk-ai.rtk --exact --disable-interactivity }
}
Write-Step 'Rollback done. Restart Claude Code.'
