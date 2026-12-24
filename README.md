# Fedora 44 dnf Metadata Failure — Forensic Package (v1.0)

**Status:** Public-safe forensic and correction layer — release-QC edition, 24 December 2026  
**Subject:** Fedora 44 `x86_64` Updates repo — `repomd.xml` checksum mismatch across ~26 mirrors; two `.zck` 404s; resolution recorded  
**Source log:** private 26-page transcript (~125k tokens; not included) — no timestamps, no dnf version banner, no command line  
**Companion manual:** *The Local-Only Windows 11 Device Hardening Field Manual* (24 December 2026) §F.3.3  
**Package version:** v1.0  
**Publication state:** correction layer released; `PUBLICATION_GATE.md` governs publication of the full forensic record.

## What this repository is

- the **forensic register** (L-01 through L-14) — every distinct value in the log, cited and annotated;
- the **audit re-adjudication** (A-01 through A-12) — the earlier audit's findings re-scored against the log;
- the **root-cause correction** — H1/H2 hypotheses, the invalid inference that must not ship, and the direct test that would close it;
- the **mirror inventory** — hostnames and paths, IPs deliberately dropped as a redaction decision;
- the **direct test scripts** — the one measurement that would establish whether the earlier audit's causal claim holds;
- local redaction tooling.

It does **not** contain the raw 26-page log. The log is evidence, not body; it contains mirror IP addresses and would need redaction before publication. The register cites every distinct value in the log; the raw log is retained privately.

## Non-negotiable rules

1. **No real identifiers in the repository.** Personal usernames, timestamps, mirror IPs and session timings stay in `.redaction-patterns.local`, which is gitignored.
2. **Do not represent the earlier audit's causal claim as proven.** Identical calculated hash across mirrors is the null hypothesis (all mirrors sync from one compose), not evidence of caching.
3. **Do not fabricate dnf options.** `repo_zdump` is not a real dnf option. `zchunk` is real (main config, not per-repo). The earlier audit got both wrong.
4. **Evidence tags are mandatory**: `[PASS]`, `[NOT RUN]`, `[UNVERIFIED]`, `[STALE]`, `[INFERENCE]`, `[CARRIED]`.
5. **The resolution is recorded and stands.** `sudo dnf clean metadata && sudo dnf makecache --refresh && sudo dnf upgrade -y`, completed with `Complete!`, DNF history id 3. That is the outcome. The cause remains unresolved: the release-QC direct test (24 Dec 2026) matched `Calculated` but did not distinguish H1/H2; see `docs/03-root-cause-and-direct-test.md`.

## Prerequisites

- Git (Windows, Unix)
- PowerShell 7 (`pwsh`) recommended; Windows PowerShell 5.1 is supported
- Optional: WSL/Fedora or a Linux host for the bash direct test

## Quick start

```powershell
git clone https://github.com/amnesiacpy/fedora44-dnf-metadata-forensics.git
cd fedora44-dnf-metadata-forensics

# Smoke test 1: check runs with no local pattern file (generic detectors only)
pwsh ./scripts/check-redaction.ps1 -Root .

# Create a local-only pattern file. Never commit it.
Copy-Item ./scripts/redaction-patterns.example.txt ./.redaction-patterns.local
notepad ./.redaction-patterns.local

# Smoke test 2: check runs with local patterns loaded
pwsh ./scripts/check-redaction.ps1 -Root .

# Integrity check
pwsh ./scripts/verify-package.ps1 -Root .

# Install the local pre-commit hook
pwsh ./scripts/install-local-hooks.ps1
```

> On a machine with only Windows PowerShell 5.1, replace `pwsh` with `powershell` and use `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\...` for direct invocation.

## Repository map

| Path | Purpose |
|---|---|
| `PUBLICATION_GATE.md` | Blocking and recommended conditions |
| `docs/01-forensic-register.md` | L-01 through L-14, every distinct value in the log |
| `docs/02-audit-readjudication.md` | A-01 through A-12, corrected scoring |
| `docs/03-root-cause-and-direct-test.md` | H1/H2, the invalid inference, the direct test |
| `docs/04-mirror-inventory.md` | 26 hosts, hostnames only, IPs dropped |
| `docs/05-redaction-register.md` | Placeholder-only redaction register |
| `docs/06-errata-ledger.md` | Audit trail template |
| `docs/07-evidence-tagging.md` | Evidence convention |
| `docs/08-publication-checklist.md` | Pre-push checklist |
| `docs/09-troubleshooting.md` | Failure modes and fixes |
| `scripts/repomd-direct-test.ps1` | PowerShell direct test |
| `scripts/repomd-direct-test.sh` | WSL/bash direct test |
| `scripts/` | Redaction check, hook installer, integrity check |

## Relationship to the Win11 manual

The [Win11 manual](https://github.com/amnesiacpy/win11-opsec-field-manual) §F.3.3 records:

> The Fedora 44 metadata failure (24 Dec 2026) — status: resolved, cause not established.  
> Repair: `sudo dnf clean metadata && sudo dnf makecache --refresh && sudo dnf upgrade -y`, completed with `Complete!`, DNF history id 3.

That is the outcome. This package is the forensic detail behind it. When the Win11 manual's §F.3.3 changes, this package must be re-read to confirm consistency.

## Release QC

See [QC-REPORT.md](QC-REPORT.md) for the release validation record (sanitization, functional tests and residual limitations).

## License

Documentation: **CC BY-SA 4.0**. Scripts and tooling: **MIT**. See [LICENSE.md](LICENSE.md).
