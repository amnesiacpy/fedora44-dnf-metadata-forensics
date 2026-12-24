<#
.SYNOPSIS
  Direct test for the Fedora 44 dnf metadata failure.

.DESCRIPTION
  Fetches repomd.xml from a Fedora mirror and hashes it (SHA-512).
  Compares against the four recorded values (one Calculated, three Expected)
  from the 24 Dec 2026 log, case-insensitively.

  Interpretation:
    - Matches one Expected: that row was current at capture; others stale
    - Matches Calculated: current content = failing client's bytes
    - Matches nothing: all recorded expectations are stale (compose moved on)
    - Fetch fails: record status and host; do not conclude root cause

  LIMITATIONS:
    - The compose may have moved on since 24 Dec 2026. If so, no match is expected.
    - Single mirror. Run against 2-3 for corroboration.
    - Does not resolve the L-06 (three expected values) or L-09 (404-after-checksum)
      anomalies. Those are log anomalies, not infrastructure questions.

.PARAMETER MirrorUrl
  Base URL of the repodata directory. Default: fedora.mirror.constant.com.

.PARAMETER ArchiveUrl
  Archive URL to also test. Optional.

.PARAMETER OutFile
  Where to save the fetched repomd.xml. Default: repomd.xml in current directory.

.EXAMPLE
  pwsh ./scripts/repomd-direct-test.ps1
  pwsh ./scripts/repomd-direct-test.ps1 -MirrorUrl 'https://dl.fedoraproject.org/pub/fedora/linux/updates/44/Everything/x86_64/repodata'
#>
[CmdletBinding()]
param(
    [string]$MirrorUrl = 'https://fedora.mirror.constant.com/fedora/linux/updates/44/Everything/x86_64/repodata',
    [string]$ArchiveUrl = '',
    [string]$OutFile = 'repomd.xml'
)

$ErrorActionPreference = 'Stop'

# Recorded values from the 24 Dec 2026 log (lowercase, joined to 128 hex chars)
$recorded = @{
    'Calculated'   = 'dc84ad28ecba8f44620e303bd959a60dd07408391b15eccdaa060ac4c4bfb5143de7344d50dec3bd73637df87b1f27b8f01424ab1c3a87fd9c3c9c06993a407d'
    'Expected-1'   = '0817c0e33f9b979d1f4d03b8501e1bc410ec4d5379465fc75752f970c5278aee1e9a1b82cf4795d59e130e5949422b033cf3f1853a942d6071231878d7b10873'
    'Expected-2'   = '54d2ef3328ce80c18e5d871925596516684f03aaf41357805e0258b5141448eaafed3ecf2417bd7ff0c0798e93425563d7dfcdef9cc2524c1a067c9a4300ff91'
    'Expected-3'   = '17c6577e379b8d0bd0a0754fbab201de57420fb262d2075b42f07c06534b7eb03126a9fe3eab9363a7cdededaaba5b851caa1259838afd7d098d78a57d3acd51'
}

function Test-Mirror {
    param([string]$BaseUrl, [string]$OutPath)
    $url = "$BaseUrl/repomd.xml"
    Write-Host "Fetching $url" -ForegroundColor Cyan
    try {
        Invoke-WebRequest -Uri $url -OutFile $OutPath -UseBasicParsing -ErrorAction Stop
    } catch {
        Write-Host "Fetch failed: $($_.Exception.Message)" -ForegroundColor Yellow
        if ($_.Exception.Response) {
            Write-Host "HTTP status: $([int]$_.Exception.Response.StatusCode)" -ForegroundColor Yellow
        }
        return $null
    }
    $hash = (Get-FileHash -LiteralPath $OutPath -Algorithm SHA512).Hash.ToLowerInvariant()
    Write-Host "SHA-512: $hash" -ForegroundColor Cyan
    return $hash
}

function Compare-Recorded {
    param([string]$Fetched, [hashtable]$Recorded)
    $matched = @()
    foreach ($k in $Recorded.Keys) {
        if ($Fetched -eq $Recorded[$k]) {
            $matched += $k
        }
    }
    return $matched
}

Write-Host "=== Direct test: current mirror ===" -ForegroundColor Green
$h = Test-Mirror -BaseUrl $MirrorUrl -OutPath $OutFile
if ($h) {
    $matches = Compare-Recorded -Fetched $h -Recorded $recorded
    if ($matches.Count -gt 0) {
        Write-Host "MATCHES: $($matches -join ', ')" -ForegroundColor Green
        Write-Host ""
        Write-Host "Interpretation:" -ForegroundColor Cyan
        if ($matches -contains 'Calculated') {
            Write-Host "  - Current content = failing client's bytes. Record this."
            Write-Host "  - H1 and H2 both compatible; direct test alone may not disambiguate."
        } elseif ($matches -match 'Expected') {
            Write-Host "  - One Expected row was current at capture; others stale."
            Write-Host "  - H2 (mid-sync fleet) is supported if the log's other rows differ."
        }
    } else {
        Write-Host "NO MATCH against any recorded value." -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Interpretation:" -ForegroundColor Cyan
        Write-Host "  - All recorded expectations are stale. The compose has moved on."
        Write-Host "  - Cannot distinguish H1 (stale client expectations) from H2 (mid-sync)"
        Write-Host "    because the current state is not what either hypothesis was about."
        Write-Host "  - Record this result. Do not conclude a root cause."
    }
}

if ($ArchiveUrl) {
    Write-Host ""
    Write-Host "=== Direct test: archive ===" -ForegroundColor Green
    $ha = Test-Mirror -BaseUrl $ArchiveUrl -OutPath "$OutFile.archive"
    if ($ha) {
        $ma = Compare-Recorded -Fetched $ha -Recorded $recorded
        if ($ma.Count -gt 0) {
            Write-Host "MATCHES: $($ma -join ', ')" -ForegroundColor Green
        } else {
            Write-Host "NO MATCH." -ForegroundColor Yellow
        }
    }
}

Write-Host ""
Write-Host "Record the full output in your evidence log. Delete repomd.xml when done." -ForegroundColor Cyan
