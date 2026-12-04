<#
.SYNOPSIS  Idempotent install of CLAUDE-MASTER-SETUP: packages, RTK, CLAUDE.md block, skills, model-router subagents, plugins.
.EXAMPLE   powershell -ExecutionPolicy Bypass -File installer\install.ps1 -Profile work -DryRun -PlanAll
.EXAMPLE   powershell -ExecutionPolicy Bypass -File installer\install.ps1 -Profile home
.NOTES     Never reinstalls a command already on PATH. Backs up before writing. Skips skill folders, subagent
           files and plugin configs that were not created by this setup, and keeps a personal default model
           in settings.json (unless -Force).
#>
[CmdletBinding()]
param(
  [ValidateSet('home','work')][Alias('Profile')][string]$ProfileName = 'home',
  [switch]$DryRun,
  [switch]$SkipPackages,
  [switch]$PlanAll,   # DryRun only: plan as if no package were installed (to review a fresh machine)
  [switch]$Force,     # replace skill folders / subagents / plugin config not created by this setup; replace a personal default model
  [string[]]$IncludeOptional = @()   # optional skills or optionalSkillGroups explicitly authorized for this run (e.g. remotion-best-practices, strategy)
)
. (Join-Path $PSScriptRoot 'lib\common.ps1')
$m = Import-Manifest
$p = Import-SetupProfile $ProfileName
Update-SessionPath
Write-Step "CLAUDE-MASTER-SETUP $($m.version)  Profile: $($p.profile)  DryRun: $DryRun"
if ($PSVersionTable.PSVersion.Major -lt 5) { throw 'Windows PowerShell 5.1 or newer is required.' }

# 1. Packages via winget (installer hash verified by winget).
#    Present command -> only the minimum version is checked (no duplicate install).
#    No admin -> machine packages use their userAlternative (user scope).
if (-not $SkipPackages) {
  if (-not $DryRun) { Assert-Command 'winget' 'Install "App Installer" from the Microsoft Store.' }
  foreach ($pkg in $m.packages) {
    if ($p.groups -notcontains $pkg.group) { continue }
    $va = '--version'; if ($pkg.versionArgs) { $va = $pkg.versionArgs }
    if ((-not $PlanAll) -and (Get-Command $pkg.command -ErrorAction SilentlyContinue)) {
      $v = Get-CommandVersion $pkg.command $va
      if (Test-MinVersion $v $pkg.minVersion) { Write-Host "  ok      $($pkg.id) $v" }
      else { Write-Warning "  old     $($pkg.id) $v < $($pkg.minVersion): run installer\update.ps1 -Packages" }
      continue
    }
    $id = $pkg.id; $scope = $pkg.scope; $override = $pkg.override; $post = @(); $pathAdd = $null; $note = ''
    if ($scope -eq 'machine' -and -not $p.allowMachineScope) {
      if (-not ($p.useUserAlternatives -and $pkg.userAlternative)) { Write-Warning "  skip    $id needs admin"; continue }
      $alt = $pkg.userAlternative
      $id = $alt.id; $scope = $alt.scope; $override = $null; $note = $alt.note; $pathAdd = $alt.addToUserPath
      if ($alt.post) { $post = @($alt.post) }
    }
    $a = @('install','--id',$id,'--exact','--source','winget','--silent','--accept-package-agreements','--accept-source-agreements','--disable-interactivity')
    if ($scope -eq 'user') { $a += @('--scope','user') }
    if ($override) { $a += @('--override',$override) }
    if ($DryRun) {
      Write-Host "  would   winget $($a -join ' ')"
      foreach ($c in $post) { Write-Host "  would   $c" }
      if ($pathAdd) { Write-Host "  would   add $pathAdd to user PATH" }
      if ($note) { Write-Host "  note    $note" }
      continue
    }
    Write-Host "  install $id ($scope)"
    & winget @a
    if ($LASTEXITCODE -ne 0) { Write-Warning "winget exit $LASTEXITCODE for $id (already installed or failed); check the output above"; }
    Update-SessionPath
    foreach ($c in $post) {
      Write-Host "  run     $c"; $parts = $c -split ' '
      & $parts[0] $parts[1..($parts.Count-1)]
      if ($LASTEXITCODE -ne 0) { Write-Warning "'$c' exit $LASTEXITCODE" }
    }
    if ($pathAdd) {
      $dir = [IO.Path]::GetFullPath([Environment]::ExpandEnvironmentVariables($pathAdd))
      if (Test-Path $dir) { Add-UserPath $dir } else { Write-Warning "Expected folder not found: $dir. $note" }
    }
    if (-not (Get-Command $pkg.command -ErrorAction SilentlyContinue)) { Write-Warning "$($pkg.command) still not on PATH. Open a new terminal and rerun. $note" }
  }
  Update-SessionPath
}

# Every package of the profile is mandatory: stop (exit 2) before touching any config if one is missing/too old.
if (-not $DryRun) {
  $missing = @()
  foreach ($pkg in $m.packages) {
    if ($p.groups -notcontains $pkg.group) { continue }
    $va = '--version'; if ($pkg.versionArgs) { $va = $pkg.versionArgs }
    $v = Get-CommandVersion $pkg.command $va
    if (-not (Test-MinVersion $v $pkg.minVersion)) { $missing += "$($pkg.command) (found '$v', need >= $($pkg.minVersion))" }
  }
  if ($missing.Count -gt 0) {
    Write-Host "ERROR: required dependencies missing or too old: $($missing -join '; ')" -ForegroundColor Red
    Write-Host 'Nothing was changed in Claude Code settings. Fix the items above (new terminal, admin or update.ps1 -Packages) and rerun.'
    exit 2
  }
}

$optSel     = @($p.optionalSkills) + @($IncludeOptional)
$optGroups  = @($p.optionalSkillGroups)
$skillList  = @($m.claude.skills | Where-Object {
  (($p.skillGroups -contains $_.group) -and (-not $_.optional -or ($optSel -contains $_.name))) -or
  (($optGroups -contains $_.group) -and (($optSel -contains $_.group) -or ($optSel -contains $_.name)))
})
$optOff     = @($m.claude.skills | Where-Object {
  ($_.optional -and ($optSel -notcontains $_.name)) -or
  (($optGroups -contains $_.group) -and ($optSel -notcontains $_.group) -and ($optSel -notcontains $_.name))
})
$pluginList = @($m.claude.plugins | Where-Object { $p.plugins -contains $_.name })

if ($DryRun) {
  Write-Step 'DryRun: RTK preview (nothing written)'
  if (Get-Command rtk -ErrorAction SilentlyContinue) { & rtk init -g --dry-run | Select-String -Pattern 'would|Nothing' }
  if ($p.rtk) { Write-Step 'DryRun: would run rtk telemetry disable (privacy, all terminals)' }
  Write-Step "DryRun: would back up, merge CLAUDE.md block, set env: $(($m.claude.settingsEnv.PSObject.Properties.Name) -join ', ')"
  Write-Step "DryRun: $($skillList.Count) skills ($($p.skillGroups -join ', ')):"
  foreach ($s in $skillList) {
    $to = Join-Path $script:ClaudeHome "skills\$($s.name)"
    $state = 'new'
    if (Test-Path $to) { if (Test-SkillManaged $s.name) { $state = 'update' } else { $state = 'CONFLICT (unmanaged, will skip)' } }
    $src = 'repo'; if ($s.fetch) { $src = "download $($s.fetch.repo)@$($s.fetch.commit.Substring(0,7))" }
    Write-Host ("  {0,-28} {1,-10} {2,-8} {3}" -f $s.name, $s.group, $state, $src)
  }
  Write-Step "DryRun: $(@($m.claude.agents).Count) subagents -> %USERPROFILE%\.claude\agents"
  foreach ($a in @($m.claude.agents)) {
    $to = Join-Path $script:ClaudeHome "agents\$($a.name).md"; $from = Join-Path $script:RepoRoot "claude\agents\$($a.name).md"
    $state = 'new'
    if (Test-Path $to) {
      if (-not (Test-AgentManaged $a.name)) { $state = 'CONFLICT (unmanaged, will skip)' }
      elseif ((Get-FileHash $to).Hash -eq (Get-FileHash $from).Hash) { $state = 'ok' } else { $state = 'update' }
    }
    Write-Host ("  {0,-28} {1,-10} {2}" -f $a.name, $a.model, $state)
  }
  Write-Step "DryRun: default model '$($m.claude.settingsModel)' only if settings.json has no personal model"
  foreach ($o in $optOff) {
    $flag = $o.name; $why = 'optional; needs authorization'
    if ($optGroups -contains $o.group) { $flag = $o.group; $why = "optional group $($o.group)" }
    Write-Host ("  {0,-28} {1,-10} disabled ({2}: -IncludeOptional {3})" -f $o.name, $o.group, $why, $flag)
  }
  foreach ($pl in $pluginList) {
    Write-Step "DryRun: plugin $($pl.id) $($pl.version) from local marketplace $($pl.marketplacePath); config -> %USERPROFILE%\$($pl.config.target) (kept if personal)"
  }
  return
}

Assert-Command 'node'   'Node.js is required (base group).'
Assert-Command 'claude' 'Claude Code CLI is required (package Anthropic.ClaudeCode).'

# 2. Backup before any write.
$backup = & (Join-Path $PSScriptRoot 'backup.ps1') -Label "pre-install-$ProfileName" | Select-Object -Last 1
New-Item -ItemType Directory -Force $script:ClaudeHome | Out-Null

# 3. RTK official integration (merges its own PreToolUse hook into settings.json; idempotent).
if ($p.rtk) {
  Assert-Command 'rtk' 'Open a new terminal or install rtk-ai.rtk.'
  Write-Step 'rtk init -g'
  & rtk @($m.claude.rtk.init)
  if ($LASTEXITCODE -ne 0) { throw "rtk init failed (exit $LASTEXITCODE). Backup: $backup" }
  # Privacy: telemetry off in every terminal, not only inside Claude Code (env var below). Idempotent.
  & rtk telemetry disable | Out-Null
  if ($LASTEXITCODE -ne 0) { Write-Warning "rtk telemetry disable exit $LASTEXITCODE; run it manually" } else { Write-Host '  ok      rtk telemetry disabled' }
}

# 4. Global CLAUDE.md: replace or append only the managed block; user content is preserved.
$srcMd = Get-Content -Raw -Encoding UTF8 (Join-Path $script:RepoRoot $m.claude.claudeMd.source)
$begin = $m.claude.claudeMd.begin; $end = $m.claude.claudeMd.end
$bi = $srcMd.IndexOf($begin); $ei = $srcMd.IndexOf($end)
$block = $srcMd.Substring($bi, $srcMd.IndexOf("`n", $ei) - $bi + 1)
$dst = Join-Path $script:ClaudeHome 'CLAUDE.md'
$cur = ''
if (Test-Path $dst) { $cur = Get-Content -Raw -Encoding UTF8 $dst }
if ($null -eq $cur) { $cur = '' }
$cbi = $cur.IndexOf($begin)
if ($cbi -ge 0) {
  $cei = $cur.IndexOf($end, $cbi); $lineEnd = $cur.IndexOf("`n", $cei)
  if ($lineEnd -lt 0) { $lineEnd = $cur.Length - 1 }
  $new = $cur.Substring(0, $cbi) + $block + $cur.Substring($lineEnd + 1)
} else {
  $sep = ''; if ($cur.Length -gt 0 -and -not $cur.EndsWith("`n")) { $sep = "`n" }
  if ($cur.Length -gt 0) { $sep += "`n" }
  $new = $cur + $sep + $block
}
if ($p.rtk -and $new -notmatch '(?m)^@RTK\.md') { $new = "@RTK.md`n`n" + $new }
Write-Utf8NoBom $dst $new
Write-Step 'CLAUDE.md managed block written'

# 5. Skills by group. Third-party folders: downloaded at a pinned commit when not redistributed,
#    and always verified with the full-folder tree hash before copying.
foreach ($s in $skillList) {
  $from = Join-Path $script:RepoRoot "claude\skills\$($s.name)"
  if ($s.fetch -and -not (Test-Path $from)) {
    Write-Host "  fetch   $($s.name) ($($s.fetch.repo)@$($s.fetch.commit.Substring(0,7)))"
    & node (Join-Path $PSScriptRoot 'lib\vendor.mjs') fetch $s.fetch.repo $s.fetch.commit $s.fetch.path $from $s.treeSha256
    if ($LASTEXITCODE -ne 0) { Write-Warning "  skip    $($s.name): download failed"; continue }
  }
  if (-not (Test-Path $from)) { Write-Warning "  skip    $($s.name): source folder missing"; continue }
  if ($s.treeSha256) {
    $h = Get-TreeHash $from
    if ($h -ne $s.treeSha256) { throw "Integrity check failed for skill $($s.name) ($h). Backup: $backup" }
  }
  $to = Join-Path $script:ClaudeHome "skills\$($s.name)"
  if ((Test-Path $to) -and -not (Test-SkillManaged $s.name) -and -not $Force) {
    Write-Warning "  skip    $($s.name): existing unmanaged skill folder (use -Force to replace)"; continue
  }
  if (Test-Path $to) { Remove-Item -Recurse -Force $to }
  New-Item -ItemType Directory -Force (Split-Path -Parent $to) | Out-Null
  Copy-Item -Recurse -Force $from $to
  Write-Utf8NoBom (Join-Path $to $script:SkillMarker) "managed by CLAUDE-MASTER-SETUP`n"
  Write-Host "  skill   $($s.name)"
}

# 5b. Skills retired from the manifest: removed only if this setup installed them.
foreach ($r in @($m.claude.removed.PSObject.Properties.Name) + @($optOff | ForEach-Object { $_.name })) {
  if (Test-SkillManaged $r) { Remove-Item -Recurse -Force (Join-Path $script:ClaudeHome "skills\$r"); Write-Host "  removed $r (retired, was managed by this setup)" }
}

# 5c. Model-router subagents (one .md per agent). Identical file -> untouched; personal file with the same name -> kept.
$agentDir = Join-Path $script:ClaudeHome 'agents'
foreach ($a in @($m.claude.agents)) {
  $from = Join-Path $script:RepoRoot "claude\agents\$($a.name).md"
  if (-not (Test-Path $from)) { Write-Warning "  skip    agent $($a.name): source file missing"; continue }
  $to = Join-Path $agentDir "$($a.name).md"
  if ((Test-Path $to) -and -not (Test-AgentManaged $a.name) -and -not $Force) {
    Write-Warning "  skip    agent $($a.name): existing personal subagent with the same name (use -Force to replace)"; continue
  }
  if ((Test-Path $to) -and ((Get-FileHash $to).Hash -eq (Get-FileHash $from).Hash)) { Write-Host "  ok      agent $($a.name) ($($a.model))"; continue }
  New-Item -ItemType Directory -Force $agentDir | Out-Null
  Copy-Item -Force $from $to
  Write-Host "  agent   $($a.name) ($($a.model))"
}

# 6. Plugins from the local, pinned marketplace (same as /plugin marketplace add + /plugin install).
foreach ($pl in $pluginList) {
  $mp = Join-Path $script:RepoRoot $pl.marketplacePath
  $h = Get-TreeHash $mp
  if ($h -ne $pl.treeSha256) { throw "Integrity check failed for plugin $($pl.id) ($h). Backup: $backup" }
  $listed = (& claude plugin list 2>$null | Out-String)
  if ($listed -notmatch [regex]::Escape($pl.id)) {
    Write-Step "plugin $($pl.id) $($pl.version)"
    & claude plugin marketplace add $mp
    & claude plugin install $pl.id
    if ($LASTEXITCODE -ne 0) { Write-Warning "plugin install failed: inside Claude Code run '/plugin marketplace add $mp' then '/plugin install $($pl.id)'" }
  } else { Write-Host "  ok      plugin $($pl.id)" }
  if ($pl.config) {
    $cfg = Join-Path $env:USERPROFILE $pl.config.target
    $personal = (Test-Path $cfg) -and -not ((Get-Content -TotalCount 1 $cfg) -like "$($script:ManagedConfigHeader)*")
    if ($personal -and -not $Force) { Write-Warning "  keep    $cfg (personal config; doctor will report differences)" }
    else {
      New-Item -ItemType Directory -Force (Split-Path -Parent $cfg) | Out-Null
      Copy-Item -Force (Join-Path $script:RepoRoot $pl.config.source) $cfg
      Write-Host "  config  $cfg"
    }
  }
}

# 7. settings.json env (merge, other keys preserved).
$pairs = @(); foreach ($e in $m.claude.settingsEnv.PSObject.Properties) { $pairs += "$($e.Name)=$($e.Value)" }
if ($pairs.Count -gt 0) {
  & node (Join-Path $PSScriptRoot 'lib\settings-env.mjs') (Join-Path $script:ClaudeHome 'settings.json') set @pairs
  if ($LASTEXITCODE -ne 0) { throw "settings env merge failed. Backup: $backup" }
}

# 7b. Default main-session model (top-level "model"): written only when absent; a personal choice is kept unless -Force.
if ($m.claude.settingsModel) {
  $ma = @((Join-Path $script:ClaudeHome 'settings.json'), 'set', $m.claude.settingsModel); if ($Force) { $ma += '--force' }
  & node (Join-Path $PSScriptRoot 'lib\settings-model.mjs') @ma
  if ($LASTEXITCODE -ne 0) { throw "settings model merge failed. Backup: $backup" }
}

Write-Step "Done. Backup: $backup. Restart Claude Code to load skills, subagents and plugins."
& (Join-Path $PSScriptRoot 'doctor.ps1') -Profile $ProfileName
exit $LASTEXITCODE
