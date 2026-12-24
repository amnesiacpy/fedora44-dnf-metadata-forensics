<#
.SYNOPSIS
  Package integrity check. Runs required-file check and redaction check.
#>
[CmdletBinding()]
param([string]$Root = ".")

$ErrorActionPreference = 'Stop'
$failures = @()

$required = @(
    'README.md','PUBLICATION_GATE.md','SECURITY.md','CONTRIBUTING.md',
    'CHANGELOG.md','LICENSE.md','.gitignore','.gitattributes','.editorconfig',
    'docs/00-scope-and-status.md','docs/01-forensic-register.md',
    'docs/02-audit-readjudication.md','docs/03-root-cause-and-direct-test.md',
    'docs/04-mirror-inventory.md','docs/05-redaction-register.md',
    'docs/06-errata-ledger.md','docs/07-evidence-tagging.md',
    'docs/08-publication-checklist.md','docs/09-troubleshooting.md',
    'scripts/redaction-patterns.example.txt','scripts/check-redaction.ps1',
    'scripts/install-local-hooks.ps1','scripts/verify-package.ps1',
    'scripts/repomd-direct-test.ps1','scripts/repomd-direct-test.sh',
    '.github/PULL_REQUEST_TEMPLATE.md','.github/workflows/redaction.yml'
)
foreach ($f in $required) {
    if (-not (Test-Path -LiteralPath (Join-Path $Root $f))) {
        $failures += "Missing required file: $f"
    }
}

$shell = Get-Command pwsh -ErrorAction SilentlyContinue
if ($shell) { $exe = 'pwsh' } else { $exe = 'powershell' }
& $exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Root 'scripts/check-redaction.ps1') -Root $Root
if ($LASTEXITCODE -ne 0) { $failures += 'Redaction check failed' }

if ($failures.Count -gt 0) {
    $failures | ForEach-Object { Write-Host $_ -ForegroundColor Red }
    exit 1
}
Write-Host 'Package integrity check passed.' -ForegroundColor Green
exit 0
