# Evidence Tagging

Every claim in the register or audit carries one of:

- `[PASS]` — evidence cited, command output or log quote included;
- `[NOT RUN]` — defined, never executed;
- `[UNVERIFIED]` — claimed, no evidence in this repository;
- `[STALE]` — superseded; superseding section named;
- `[INFERENCE]` — derived, not observed;
- `[CARRIED]` — present in the audited source, body not yet assembled here.

## Application to the log

| Claim | Tag | Reason |
|---|---|---|
| 26 mirrors observed | `[PASS]` | Mirror list is in the log |
| Same calculated hash across mirrors | `[PASS]` | Every checksum block shows the same value |
| Identical hash proves caching | `[INFERENCE]` (invalid) | Must be corrected to `[UNVERIFIED]` |
| Stale local cache root cause | `[UNVERIFIED]` | Not established; release-QC direct test matched `Calculated` |
| Root cause resolved | `[UNVERIFIED]` | Direct test ran but did not distinguish H1/H2 |
| Release-QC direct test result | `[PASS]` | 24 Dec 2026 15:12 UTC; fetched hash matched `Calculated` |
| Fedora 44 metadata failure resolved | `[PASS]` | `Complete!`, DNF history id 3 |
| Three distinct `Expected` values in one entry | `[PASS]` | Present in log; anomaly unresolved |
| `.zck` 404s after checksum failures | `[PASS]` | Present in log; sequencing anomaly |

## Rule

A claim without a tag is a publication defect.
