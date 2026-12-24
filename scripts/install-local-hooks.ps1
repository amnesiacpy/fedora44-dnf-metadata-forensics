<#
.SYNOPSIS
  Installs a local pre-commit hook that runs the redaction check.
#>
[CmdletBinding()]
param([switch]$Force)

$ErrorActionPreference = 'Stop'

$top = & git rev-parse --show-toplevel 2>$null
if ($LASTEXITCODE -ne 0 -or -not $top) {
    Write-Error "Not inside a git repository. Run from the repository root."
    exit 2
}
$gitDir = & git rev-parse --git-dir
if (-not [System.IO.Path]::IsPathRooted($gitDir)) {
    $gitDir = Join-Path $top $gitDir
}
$hookDir = Join-Path $gitDir 'hooks'
if (-not (Test-Path -LiteralPath $hookDir)) {
    New-Item -ItemType Directory -Path $hookDir -Force | Out-Null
}

$hook = Join-Path $hookDir 'pre-commit'
if (Test-Path -LiteralPath $hook) {
    if (-not $Force) {
        Write-Error "A pre-commit hook already exists. Re-run with -Force to back it up and replace it."
        exit 2
    }
    Copy-Item -LiteralPath $hook -Destination "$hook.bak" -Force
    Write-Host "Existing hook backed up to $hook.bak"
}

$lines = @(
    '#!/bin/sh'
    'set -e'
    'if command -v pwsh >/dev/null 2>&1; then'
    '  pwsh -NoProfile -ExecutionPolicy Bypass -File "./scripts/check-redaction.ps1" -Root .'
    'elif command -v powershell >/dev/null 2>&1; then'
    '  powershell -NoProfile -ExecutionPolicy Bypass -File "./scripts/check-redaction.ps1" -Root .'
    'else'
    '  echo "Redaction hook: no PowerShell found. Commit blocked." >&2'
    '  exit 1'
    'fi'
)
$content = ($lines -join "`n") + "`n"

[System.IO.File]::WriteAllText($hook, $content, (New-Object System.Text.UTF8Encoding($false)))

$isUnix = $false
if ($PSVersionTable.PSVersion.Major -ge 6) {
    if ($PSVersionTable['Platform'] -eq 'Unix') { $isUnix = $true }
}
if ($isUnix) { & chmod +x $hook }

Write-Host "Installed pre-commit hook at $hook"
Write-Host "Verify: git commit --allow-empty -m hook-test"
Write-Host "Restore: Copy-Item '$hook.bak' '$hook' -Force   (only if a backup exists)"
