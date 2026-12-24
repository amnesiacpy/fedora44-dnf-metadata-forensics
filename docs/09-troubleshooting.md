# Troubleshooting

| Symptom | Cause | Check | Fix |
|---|---|---|---|
| `Copy-Item` of example patterns fails | File missing | `Test-Path ./scripts/redaction-patterns.example.txt` | Pull v1.0 |
| Check errors with invalid pattern | Backslash in a literal path is a regex escape | Run with `-NoLocalPatterns` | Escape as `\\`; check reports `bad-pattern` |
| A pattern never matches | Trailing space or CR | Echo lines in brackets | Script trims; re-save |
| Hook fails "cannot execute" | CRLF in shebang | Inspect first byte | Reinstall; `.gitattributes` enforces LF |
| Hook works in Git Bash, not IDE | `pwsh` not on PATH | `where.exe pwsh` | Installer falls back to `powershell` |
| Commit blocked by policy, not hits | No execution-policy bypass | `Get-ExecutionPolicy` | Installer passes `-Bypass` |
| Existing pre-commit overwritten | No guard | Look for `pre-commit.bak` | Re-run with `-Force` |
| Commit blocked for everyone | Exit 2 from missing local file | Run the check | v1.0 runs generic detectors without local file |
| Mirror IPs flagged as hits | Log dump tracked | `git ls-files \| Select-String transcript` | Remove log; use register instead |
| `repo_zdump` appears as valid option | Audit record uncorrected | Search the repo | A-11; must return no hits in docs |
| Reader believes causal claim is proven | A-02 not applied | Search for "proves caching" | A-02; must return no hits |
| Direct test matches nothing | Compose has moved on | Run test against archive | Note result; do not conclude root cause |
| Direct test matches `Calculated` | Current content = failing client's bytes | Compare carefully | That is a finding; record it |
| Direct test fails TLS on 5.1 | Old `Invoke-WebRequest` | — | Use `-UseBasicParsing` or run in WSL |
| Direct test writes `repomd.xml` to cwd | Expected behaviour | `git status --short` | `.gitignore` excludes it |
| GitHub shows no license badge | GitHub does not auto-detect the split-license wording | Inspect `LICENSE.md` | Deliberate choice: CC BY-SA 4.0 for documentation, MIT for scripts |
