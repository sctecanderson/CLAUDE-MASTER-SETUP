<#
.SYNOPSIS  Backup of every file the setup manages, to %USERPROFILE%\.claude-backups\<timestamp>.
.OUTPUTS   The backup folder path.
#>
[CmdletBinding()] param([string]$Label = 'manual')
. (Join-Path $PSScriptRoot 'lib\common.ps1')

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$dest  = Join-Path $script:BackupRoot "$stamp-$Label"
New-Item -ItemType Directory -Force $dest | Out-Null

$index = @()
foreach ($item in Get-ManagedItems) {
  $exists = Test-Path $item.Path
  if ($exists) {
    $target = Join-Path $dest $item.Key
    New-Item -ItemType Directory -Force (Split-Path -Parent $target) | Out-Null
    Copy-Item -Recurse -Force $item.Path $target
  }
  $index += [pscustomobject]@{ key = $item.Key; existed = $exists }
}
Write-Utf8NoBom (Join-Path $dest 'backup-index.json') ($index | ConvertTo-Json)
Write-Host "Backup: $dest"
$dest
