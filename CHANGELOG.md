# Changelog

## v1.0 — 24 December 2026

**Release-QC pass (24 Dec 2026):** applied CC BY-SA 4.0 + MIT; removed residual hostname, timestamp and source-transcript identifiers; restored code fences/tables; fixed the bash Expected-match condition; executed both direct-test scripts (PowerShell and WSL) — fetched content matched `Calculated` (recorded as a post-capture result; cause remains UNVERIFIED); pinned `actions/checkout` to a commit SHA with read-only workflow permissions; added `QC-REPORT.md`. All redaction and package-integrity checks pass.

- Initial forensic corrections package for the Fedora 44 dnf metadata failure.
- Forensic register (L-01 through L-14) — every distinct value in the log, cited.
- Audit re-adjudication (A-01 through A-12) — earlier findings re-scored.
- Root-cause correction: H1/H2 stated, invalid inference identified, direct test provided.
- Mirror inventory: hostnames only, IPs dropped.
- `repo_zdump` marked as fabricated; `zchunk` correctly described as main-config boolean.
- Direct test scripts (PowerShell and bash).
- Redaction register and tooling adapted from companion packages.
- Publication gate split repository-level and content-level.

## Manual baseline

- Source log: private 26-page transcript (~125k tokens; not included).
- Resolution record: Win11 manual §F.3.3 (24 December 2026), `Complete!`, DNF history id 3.
