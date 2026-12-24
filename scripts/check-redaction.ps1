<#
.SYNOPSIS
  Redaction gate for the repository.

.DESCRIPTION
  Two layers:
    1. Generic detectors that need no secret input (email, GUID, SID, user-profile path,
       private-key header, public IPv4 with resolver allowlist). These always run.
    2. Local patterns from .redaction-patterns.local, when that file exists.

  Exit codes: 0 clean, 1 hits, 2 usage error.
#>
[CmdletBinding()]
param(
    [string]$Root = ".",
    [switch]$NoLocalPatterns
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Get-ScanFiles {
    param([string]$RootPath)
    $git = Get-Command git -ErrorAction SilentlyContinue
    if ($git) {
        Push-Location -LiteralPath $RootPath
        try {
            $tracked = & git ls-files 2>$null
            if ($LASTEXITCODE -eq 0 -and $tracked) {
                $items = @()
                foreach ($rel in $tracked) {
                    $p = Join-Path $RootPath ($rel -replace '/', '\')
                    if (Test-Path -LiteralPath $p -PathType Leaf) {
                        $items += Get-Item -LiteralPath $p
                    }
                }
                if ($items.Count -gt 0) { return $items }
            }
        } finally { Pop-Location }
    }
    Get-ChildItem -LiteralPath $RootPath -Recurse -File -Force |
        Where-Object { $_.FullName -notmatch '\\\.git\\' -and $_.Name -ne '.redaction-patterns.local' }
}

# Include .log in text scan since the raw log is .txt or .log.
$textExtensions = @('.md','.txt','.log','.ps1','.psm1','.psd1','.sh','.yml','.yaml',
                   '.json','.toml','.csv','.xml')
$bannedNames = @('.redaction-patterns.local')
$bannedExtensions = @('.kdbx','.ics','.wsl','.exe','.msi','.iso','.pem','.key','.env')

# Well-known public resolver IPs. Mirror IPs are NOT allowlisted; they are the redaction target.
$publicIpAllowlist = @(
    '1.1.1.1','1.0.0.1',
    '8.8.8.8','8.8.4.4',
    '9.9.9.9','149.112.112.112',
    '208.67.222.222','208.67.220.220',
    '208.67.222.123','208.67.220.123'
)

$generic = @(
    @{ Name = 'email';        Pattern = '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' },
    @{ Name = 'guid';         Pattern = '\{[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}\}' },
    @{ Name = 'profile-path'; Pattern = '[A-Za-z]:\\Users\\[^\\\s]+' },
    @{ Name = 'sid';          Pattern = '\bS-1-5-21-[0-9-]+\b' },
    @{ Name = 'private-key';  Pattern = '-----BEGIN [A-Z ]*PRIVATE KEY-----' },
    @{ Name = 'ipv4-public';  Pattern = '\b(?!10\.|127\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)\d{1,3}(\.\d{1,3}){3}\b' }
)

$localPatterns = @()
if (-not $NoLocalPatterns) {
    $pf = Join-Path $Root '.redaction-patterns.local'
    if (Test-Path -LiteralPath $pf) {
        $localPatterns = @(Get-Content -LiteralPath $pf |
            ForEach-Object { $_.Trim() } |
            Where-Object { $_ -and -not $_.StartsWith('#') })
    }
}

$hits = New-Object 'System.Collections.Generic.List[object]'

foreach ($f in Get-ScanFiles -RootPath $Root) {
    if ($bannedNames -contains $f.Name) {
        $hits.Add([pscustomobject]@{ File = $f.FullName; Line = 0; Class = 'banned-name'; Detail = $f.Name })
        continue
    }
    if ($f.Extension -and ($bannedExtensions -contains $f.Extension.ToLowerInvariant())) {
        $hits.Add([pscustomobject]@{ File = $f.FullName; Line = 0; Class = 'banned-extension'; Detail = $f.Extension.ToLowerInvariant() })
        continue
    }

    $isText = (-not $f.Extension) -or ($textExtensions -contains $f.Extension.ToLowerInvariant()) -or
              ($f.Name -in @('.gitignore','.gitattributes'))
    if (-not $isText) { continue }

    $n = 0
    foreach ($line in Get-Content -LiteralPath $f.FullName) {
        $n++
        foreach ($g in $generic) {
            try {
                if ($line -match $g.Pattern) {
                    $matched = $Matches[0]
                    if ($g.Name -eq 'ipv4-public' -and ($publicIpAllowlist -contains $matched)) {
                        continue
                    }
                    $hits.Add([pscustomobject]@{ File = $f.FullName; Line = $n; Class = $g.Name; Detail = 'generic detector' })
                }
            } catch {
                $hits.Add([pscustomobject]@{ File = $f.FullName; Line = $n; Class = 'bad-pattern'; Detail = $g.Name })
            }
        }
        foreach ($lp in $localPatterns) {
            try {
                if ($line -match $lp) {
                    $hits.Add([pscustomobject]@{ File = $f.FullName; Line = $n; Class = 'local-pattern'; Detail = 'local pattern match' })
                }
            } catch {
                $hits.Add([pscustomobject]@{ File = $f.FullName; Line = $n; Class = 'bad-pattern'; Detail = 'invalid regex in .redaction-patterns.local' })
            }
        }
    }
}

if ($hits.Count -gt 0) {
    $hits | ForEach-Object { Write-Host ("{0}:{1}: [{2}] {3}" -f $_.File, $_.Line, $_.Class, $_.Detail) -ForegroundColor Red }
    Write-Host ("Redaction check failed: {0} hit(s). Values are not echoed." -f $hits.Count) -ForegroundColor Red
    exit 1
}

Write-Host ("Redaction check passed. Local patterns loaded: {0}." -f $localPatterns.Count) -ForegroundColor Green
exit 0
