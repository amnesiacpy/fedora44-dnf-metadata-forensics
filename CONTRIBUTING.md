# Contributing

1. No personal identifiers, mirror IPs, or session timings in tracked files.
2. Tag every claim with `[PASS]`, `[NOT RUN]`, `[UNVERIFIED]`, `[STALE]`, `[INFERENCE]`,
   or `[CARRIED]`.
3. Vendor/dnf claims require source and access date.
4. Do not add dnf options you have not verified against the current dnf configuration
   documentation. Mark them `[UNVERIFIED]` if included.
5. Do not remove status banners that supersede earlier text.
6. Do not echo matched values in logs, issues or pull-request text. Cite file and line.
7. Run `pwsh ./scripts/check-redaction.ps1 -Root .` before committing.
8. Keep `.redaction-patterns.local` local only.
9. Do not claim the earlier audit's causal inference is proven.
10. Do not represent the root cause as established. The release-QC direct test in §03 was
    run (matched `Calculated`) but did not distinguish H1/H2; the cause remains UNVERIFIED.
11. Behaviour changes to scripts require a row in `docs/09-troubleshooting.md`.
12. When editing §03, re-check the Win11 manual §F.3.3 to confirm consistency.
