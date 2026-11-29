<#
.SYNOPSIS  Copy the project-memory templates into a project. Never overwrites existing files.
.EXAMPLE   powershell -ExecutionPolicy Bypass -File installer\new-project-memory.ps1 -Path C:\dev\minha-loja -Name "Minha Loja" -DryRun
           CLAUDE.md goes to the project root; the other files go to docs\.
#>
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Path, [string]$Name = '', [switch]$DryRun)
. (Join-Path $PSScriptRoot 'lib\common.ps1')
$m = Import-Manifest
if (-not (Test-Path $Path -PathType Container)) { throw "Project folder not found: $Path" }
if (-not $Name) { $Name = Split-Path -Leaf (Resolve-Path $Path) }
$src = Join-Path $script:RepoRoot $m.templates.projectMemory
foreach ($f in $m.templates.files) {
  $dest = Join-Path $Path 'docs'; if ($f -eq 'CLAUDE.md') { $dest = $Path }
  $target = Join-Path $dest $f
  if (Test-Path $target) { Write-Host "  exists  $target (kept)"; continue }
  Write-Host "  create  $target"
  if ($DryRun) { continue }
  New-Item -ItemType Directory -Force $dest | Out-Null
  $text = (Get-Content -Raw -Encoding UTF8 (Join-Path $src $f)).Replace('{{PROJETO}}', $Name).Replace('{{MARCA}}', $Name)
  Write-Utf8NoBom $target $text
}
