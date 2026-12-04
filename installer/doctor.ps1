<#
.SYNOPSIS  Read-only verification of tools, hooks, skills and CLAUDE.md. Exit code = number of failures.
#>
[CmdletBinding()] param([ValidateSet('home','work')][Alias('Profile')][string]$ProfileName = 'home')
. (Join-Path $PSScriptRoot 'lib\common.ps1')
$ErrorActionPreference = 'Continue'
$m = Import-Manifest; $p = Import-SetupProfile $ProfileName
Update-SessionPath
$fail = 0
function Test-Check([string]$Name, [bool]$Ok, [string]$Detail = '') {
  $tag = 'FAIL'; if ($Ok) { $tag = ' ok ' } else { $script:fail++ }
  Write-Host ("[{0}] {1,-34} {2}" -f $tag, $Name, $Detail)
}

foreach ($pkg in $m.packages) {
  if ($p.groups -notcontains $pkg.group) { continue }
  $c = Get-Command $pkg.command -ErrorAction SilentlyContinue | Select-Object -First 1
  $va = '--version'; if ($pkg.versionArgs) { $va = $pkg.versionArgs }
  $v = Get-CommandVersion $pkg.command $va
  Test-Check "cmd $($pkg.command) >= $($pkg.minVersion)" (($null -ne $c) -and (Test-MinVersion $v $pkg.minVersion)) "$v"
}

$settingsPath = Join-Path $script:ClaudeHome 'settings.json'
$settings = $null
try { $settings = Get-Content -Raw -Encoding UTF8 $settingsPath | ConvertFrom-Json } catch {}
Test-Check 'settings.json valid JSON' ($null -ne $settings) $settingsPath

if ($p.rtk) {
  $v = (& rtk --version) 2>$null
  Test-Check 'rtk version' ($v -match '^rtk \d') "$v"
  $hooks = @()
  if ($settings -and $settings.hooks -and $settings.hooks.PreToolUse) {
    foreach ($h in $settings.hooks.PreToolUse) { foreach ($x in $h.hooks) { if ($x.command -eq $m.claude.rtk.expectedHook) { $hooks += $h.matcher } } }
  }
  Test-Check 'rtk hook registered once' ($hooks.Count -eq 1) "matcher: $($hooks -join ',')"
  $out = '{"tool_name":"Bash","tool_input":{"command":"git status"}}' | & rtk hook claude
  Test-Check 'rtk hook rewrites git status' ("$out" -match 'rtk git status') ''
  $out2 = '{"tool_name":"Bash","tool_input":{"command":"git status"}}' | & rtk hook claude
  Test-Check 'rtk hook grants no permission' ("$out2" -notmatch '"permissionDecision"\s*:\s*"allow"') ''
  $t = (& rtk telemetry status) 2>$null | Out-String
  Test-Check 'rtk telemetry disabled' ($t -match 'enabled:\s+no') ''
  Test-Check 'RTK.md present' (Test-Path (Join-Path $script:ClaudeHome 'RTK.md')) ''
}

$md = Join-Path $script:ClaudeHome 'CLAUDE.md'
$mdText = ''; if (Test-Path $md) { $mdText = Get-Content -Raw -Encoding UTF8 $md }
$count = ([regex]::Matches($mdText, [regex]::Escape($m.claude.claudeMd.begin))).Count
Test-Check 'CLAUDE.md managed block (1x)' ($count -eq 1) "$((Get-Item $md -ErrorAction SilentlyContinue).Length) bytes"
if ($p.rtk) { Test-Check 'CLAUDE.md @RTK.md (1x)' (([regex]::Matches($mdText, '(?m)^@RTK\.md')).Count -eq 1) '' }

$optGroups = @($p.optionalSkillGroups)
$names = @()
foreach ($s in $m.claude.skills) {
  $inGroup = $p.skillGroups -contains $s.group
  $inOptGroup = $optGroups -contains $s.group
  if (-not $inGroup -and -not $inOptGroup) { continue }
  $f = Join-Path $script:ClaudeHome "skills\$($s.name)\SKILL.md"
  if ($s.optional -and -not (Test-Path $f)) { Test-Check "optional $($s.name)" $true 'disabled (needs authorization)'; continue }
  if ($inOptGroup -and -not (Test-Path $f)) { Test-Check "optional $($s.name)" $true "disabled (optional group $($s.group))"; continue }
  $ok = Test-Path $f; $detail = $s.group
  if ($ok) {
    $fm = (Get-Content -Encoding UTF8 -TotalCount 3 $f) -join "`n"
    if ($fm -notmatch "(?m)^name:\s*$([regex]::Escape($s.name))\s*$") { $ok = $false; $detail = 'frontmatter name differs from folder' }
  }
  if ($ok -and $s.treeSha256) { if ((Get-TreeHash (Split-Path -Parent $f)) -ne $s.treeSha256) { $ok = $false; $detail = 'folder hash mismatch' } else { $detail = "$($s.group), folder hash ok" } }
  Test-Check "skill $($s.name)" $ok $detail
  $names += $s.name
}
foreach ($r in $m.claude.removed.PSObject.Properties.Name) {
  Test-Check "removed skill $r absent" (-not (Test-SkillManaged $r)) ''
}
# Model-router subagents: present, same name in frontmatter, expected model, managed by this setup.
foreach ($a in @($m.claude.agents)) {
  if (-not $a) { continue }
  $f = Join-Path $script:ClaudeHome "agents\$($a.name).md"
  $ok = Test-Path $f; $detail = $a.model
  if ($ok) {
    $t = Get-Content -Raw -Encoding UTF8 $f
    if ($t -notmatch "(?m)^name:\s*$([regex]::Escape($a.name))\s*$") { $ok = $false; $detail = 'frontmatter name differs' }
    elseif ($t -notmatch "(?m)^model:\s*$([regex]::Escape($a.model))\s*$") { $ok = $false; $detail = "model is not $($a.model)" }
    elseif (-not (Test-AgentManaged $a.name)) { $detail = "$($a.model), personal file (not managed)" }
  }
  Test-Check "agent $($a.name)" $ok $detail
}
if ($m.claude.settingsModel) {
  $cur = $null; if ($settings) { $cur = $settings.model }
  $d = "settings.json model: $cur"; if ($cur -and $cur -ne $m.claude.settingsModel) { $d = "personal choice kept: $cur" }
  Test-Check "default model set ($($m.claude.settingsModel) recommended)" ([bool]$cur) $d
}

# Same skill name also delivered by the claude.ai account sync -> duplicate.
$synced = @()
$sd = Join-Path $script:ClaudeHome 'skills\synced'
if (Test-Path $sd) { $synced = @(Get-ChildItem $sd -Recurse -Depth 2 -Filter SKILL.md -ErrorAction SilentlyContinue | ForEach-Object { $_.Directory.Name }) }
$clash = @($names | Where-Object { $synced -contains $_ })
Test-Check 'no clash with synced skills' ($clash.Count -eq 0) ($clash -join ', ')

foreach ($pl in @($m.claude.plugins | Where-Object { $p.plugins -contains $_.name })) {
  $en = $false
  if ($settings -and $settings.enabledPlugins) { $en = [bool]($settings.enabledPlugins.PSObject.Properties | Where-Object { $_.Name -eq $pl.id -and $_.Value }) }
  Test-Check "plugin $($pl.id) enabled" $en ''
  $ip = $null
  $ipf = Join-Path $script:ClaudeHome 'plugins\installed_plugins.json'
  if (Test-Path $ipf) {
    $j = Get-Content -Raw -Encoding UTF8 $ipf | ConvertFrom-Json
    $entry = $j.plugins.PSObject.Properties | Where-Object { $_.Name -eq $pl.id } | Select-Object -First 1
    if ($entry) { $ip = @($entry.Value)[0] }
  }
  $ok = $false; $detail = 'not installed'
  if ($ip) {
    $hh = Get-TreeHash $ip.installPath
    $ok = ($ip.version -eq $pl.version) -and ($hh -eq $pl.treeSha256)
    $detail = "v$($ip.version), audited commit $($pl.auditedCommit.Substring(0,7))"; if (-not $ok) { $detail = "v$($ip.version) differs from audited files" }
  }
  Test-Check "plugin $($pl.name) = audited files" $ok $detail
  $cfg = Join-Path $env:USERPROFILE $pl.config.target
  $txt = ''; if (Test-Path $cfg) { $txt = Get-Content -Raw $cfg }
  $bad = @()
  foreach ($k in $pl.expect.PSObject.Properties) { if ($txt -notmatch "(?m)^$($k.Name)=[`"']?$([regex]::Escape($k.Value))[`"']?\s*$") { $bad += $k.Name } }
  if ($txt -match '(?m)^(GEMINI|OPENAI|GROQ)_API_KEY=\S') { $bad += 'API key present' }
  Test-Check "plugin $($pl.name) config (local only)" ($bad.Count -eq 0) ($bad -join ', ')
}

# Duplicate tools: other token/caveman layers that would conflict.
$dupes = @()
if (Test-Path (Join-Path $script:ClaudeHome 'hooks')) { $dupes += Get-ChildItem (Join-Path $script:ClaudeHome 'hooks') -Filter 'caveman*' -Name }
if ($settings -and $settings.env -and $settings.env.ANTHROPIC_BASE_URL) { $dupes += 'ANTHROPIC_BASE_URL (proxy)' }
foreach ($n in 'ultracave','megacave','token-saviour') { if (Test-Path (Join-Path $script:ClaudeHome "skills\$n")) { $dupes += "skill $n" } }
Test-Check 'no duplicate/proxy layers' ($dupes.Count -eq 0) ($dupes -join ', ')

Write-Host "Failures: $fail"
exit $fail
