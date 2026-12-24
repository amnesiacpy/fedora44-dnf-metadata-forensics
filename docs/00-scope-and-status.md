# Scope and Status

## Status tags

- `[PASS]` verified — command output or source included
- `[NOT RUN]` defined, never executed
- `[UNVERIFIED]` claimed, no evidence in this repository
- `[STALE]` true when written, superseded
- `[INFERENCE]` derived, not observed
- `[CARRIED]` present in the audited source, body not yet assembled here

## Supersession rule

Each section carries a status date. A later dated status overrides earlier undated text.
No section may state as fact a state the appendices record as unverified.

## Completeness rule

The source log is 26 pages, ~125k tokens, no timestamps, no dnf version banner, no
command line. This repository holds the forensic register and audit corrections; the raw
log is not reproduced here.

The **resolution** is complete and stands: `sudo dnf clean metadata && sudo dnf makecache
--refresh && sudo dnf upgrade -y`, finished with `Complete!`, DNF history id 3. The
**cause** remains unresolved: the release-QC direct test (24 Dec 2026) matched
`Calculated` and did not distinguish H1 from H2. See §03.

## Self-application rule

This repository obeys its own evidence-tagging rule. Statements about the log carry a
tag or a reference to the register entry that establishes them.
