# Release QC Report — fedora44-dnf-metadata-forensics v1.0

**Release-QC date:** 24 December 2026 · **License:** CC BY-SA 4.0 (documentation) + MIT (scripts), see [LICENSE.md](LICENSE.md).
**Scope:** release hygiene and functional checks of the forensic/correction layer. The raw transcript and mirror IP list are not included.

## Release edits

- Replaced the publication-blocker `LICENSE.md` with the chosen split license (CC BY-SA 4.0 + MIT).
- Removed residual real identifiers from the supplied drafts: local account name, session-panel timestamp values and the original transcript filename were replaced with placeholders or generic wording. The raw-log filename patterns and `.gitignore` now use placeholders.
- Rewrote `README.md` with working quick-start commands and the corrected source-log description.
- Restored code fences around hash blocks, the repair commands and the recorded checksum values; removed stray transcript language labels; escaped inline-code pipes in table rows.
- Fixed `scripts/repomd-direct-test.sh` so a match on `Expected1`/`Expected2`/`Expected3` prints the Expected interpretation; previously the test only matched the literal word `Expected` with spaces.
- Fixed `scripts/check-redaction.ps1`: non-Git fallback now excludes the local-only `.redaction-patterns.local` file while git mode still flags it if tracked.
- **Ran the direct test during release QC** and recorded the result in `docs/03-root-cause-and-direct-test.md`: both the PowerShell and WSL/bash variants fetched the current mirror and returned **MATCHES: Calculated** (SHA-512 `dc84…407d`, 7,058 bytes, 15:12:47 UTC). Cause remains `[UNVERIFIED]`; L-06/L-09 remain open. Related docs were annotated so the new result is not confused with the original audit timeline.
- Updated publication-status/gate wording and the chosen license; pinned `actions/checkout` to a commit SHA, set read-only workflow permissions and disabled persisted credentials.
- Added this report.

## Checks run

| Check | Result |
|---|---|
| `verify-package.ps1 -Root .` (Windows PowerShell 5.1) | **PASS** — all 27 required files present; “Package integrity check passed.” |
| `check-redaction.ps1 -Root .` with no local patterns | **PASS** — 0 hits |
| Same check after copying `redaction-patterns.example.txt` to `.redaction-patterns.local` | **PASS** — 6 local patterns loaded, 0 hits |
| Local-pattern detection self-test | **PASS** — shared redaction pipeline blocked a synthetic sentinel with exit 1; clean after removal |
| PowerShell syntax (AST parse) | **PASS** — 4/4 scripts, 0 errors |
| `bash -n scripts/repomd-direct-test.sh` | **PASS** — exit 0 |
| `repomd-direct-test.ps1` run | **PASS** — fetched 7,058 B; SHA-512 matched `Calculated`; exit 0 |
| `repomd-direct-test.sh` run in WSL Ubuntu 24.04 | **PASS** — same fetch and hash; printed “MATCHES: Calculated”; exit 0 |
| Markdown structure | **PASS** — 17 Markdown files; fences balanced, table column counts consistent, relative links resolve |
| Credential/identifier sweep | **PASS** — no local username, timestamp values, mirror IPs, tokens or private keys found; hashes are public repodata values |

## Not verified here / still open

- The cause is **not** resolved. The direct test matched `Calculated`; the earlier invalid inference (“identical hashes prove caching”) still does not ship. L-06 (three distinct Expected sha512 values) and L-09 (404-after-checksum sequencing) remain open.
- The raw 26-page transcript and the 26 mirror IPs are not included; publication of any raw log requires redaction first.
- `scripts/install-local-hooks.ps1` is syntax-checked but was not executed in this release environment because Git for Windows was not installed; it runs only in a cloned Git repository. The GitHub Actions workflow exercises the redaction and integrity scripts on a Windows runner after push.
