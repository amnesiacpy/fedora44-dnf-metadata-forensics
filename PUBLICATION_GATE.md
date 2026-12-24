# Publication Gate — v1.0

## Classification rule

An item is **Blocking** if leaving it unfixed would (a) contradict the forensic record,
(b) publish an identifier, or (c) assert a cause that is not established. Everything else is
**Recommended**.

> **Scope of this gate (release-QC update, 24 Dec 2026).** This gate governs publication of the **raw log and full forensic record**, which are not in this repository. The correction/forensic layer itself is published under the split license in `LICENSE.md`. The raw-log and content items below remain open.

## Blocking — repository-level

1. Redaction check passes with the local pattern file loaded.
2. No tracked `.redaction-patterns.local` or banned binary.
3. `git log --all -- .redaction-patterns.local` is empty.
4. `.gitignore` excludes pattern variants and raw-log dumps.
5. Quick start works from a fresh clone (both smoke tests + integrity check).
6. License selected for this release: CC BY-SA 4.0 for documentation and MIT for scripts; `LICENSE.md` replaced. [DONE 24 Dec 2026]
7. `.gitattributes` present with LF enforcement.

## Blocking — content-level

8. **Earlier audit's invalid inference corrected.** §03 states that identical calculated
   hash across 26 mirrors is the null hypothesis, not evidence of caching.
9. **`repo_zdump` never appears as a real dnf option.** §02 marks it as fabricated.
10. **`zchunk` correctly described** as a main-config boolean, not per-repo; `*.zchunk=False`
    scoping marked as malformed.
11. **Root cause remains unresolved.** The release-QC direct test (24 Dec 2026) matched
    `Calculated` and is recorded in §03; it did not distinguish H1/H2. L-06 and L-09
    remain open. Do not claim a proven cause without new evidence.
12. **Raw log not published unredacted.** If published, it must have the 26 mirror IPs
    dropped and any session-timing artefacts redacted.
13. **Mirror IP column dropped from `04-mirror-inventory.md`.** Hostnames only.
14. **Session-panel timestamps are not used as device-identifying facts.**

## Recommended

- Date every dnf source claim (Fedora release notes, Red Hat BZs 1706321 and 1731679).
- Add a "what was verified vs what was written" summary to the README introduction.
- Cross-reference both companion packages (Win11 §F.3.3, Cloudflare if applicable).
- Run the direct test against more than one mirror and record all results.

## Stop conditions

- Non-empty redaction check output.
- Tracked pattern file or raw-log dump with IPs.
- A claim that the earlier audit's causal claim is proven.
- `repo_zdump` appearing as a valid dnf option in any file.
- A root-cause statement without the direct test behind it.
