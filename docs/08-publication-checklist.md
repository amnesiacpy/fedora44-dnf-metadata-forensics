# Pre-Push Checklist

Repository level:

- [ ] Both smoke tests pass from a fresh clone.
- [ ] Redaction check passes with the local pattern file loaded.
- [ ] `scripts/verify-package.ps1` passes.
- [ ] No `.redaction-patterns.local` in `git ls-files` and none in `git log --all`.
- [ ] No `*source-transcript*.txt` raw log dump tracked.
- [ ] No `.kdbx`, `.ics`, `.wsl`, `.exe`, `.msi`, `.iso`, `.pem`, `.key`, `.env` tracked.
- [ ] `repomd.xml` untracked after any direct test.
- [ ] Pre-commit hook installed and observed to run.
- [ ] `.gitattributes` present; `git ls-files --eol` shows LF.
- [x] License selected (`CC BY-SA 4.0` documentation + `MIT` scripts) and `LICENSE.md` replaced.
- [ ] `CHANGELOG.md` entries dated.
- [ ] Every script behaviour change has a row in `docs/09-troubleshooting.md`.

Content level:

- [ ] A-02 corrected — identical hash framed as null hypothesis, not proof.
- [ ] A-11 corrected — `repo_zdump` marked fabricated, `zchunk` described correctly.
- [ ] A-09, A-10 corrections applied.
- [ ] A-12 outcome recorded — `Complete!`, DNF history id 3.
- [ ] L-06 and L-09 anomalies marked OPEN.
- [x] Release-QC direct test run and recorded (24 Dec 2026, matched `Calculated`); root cause remains `[UNVERIFIED]`.
- [ ] Mirror IPs dropped from `docs/04-mirror-inventory.md`.
- [ ] Session timestamps redacted.

Cross-package level:

- [ ] Win11 manual §F.3.3 references match this package.
- [ ] No claim in this package contradicts the Win11 manual's §F.3.3 resolution.
