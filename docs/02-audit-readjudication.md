# Audit Re-Adjudication — A-01 through A-12

> **Post-capture addendum (24 December 2026, 15:12 UTC).** The text below was written
> from the original log, before a direct test was run. During release QC the direct
> test was executed: the current mirror returned a SHA-512 equal to `Calculated`, not
> any `Expected` value. That result is compatible with both H1 and H2 and does not
> resolve L-06/L-09 or establish a root cause. The invalid-inference finding stands.
> See `docs/03-root-cause-and-direct-test.md`.

## Purpose

The earlier audit of this log made twelve findings. Some stand. One is wrong. Some need
narrowing. This document re-scores each finding against the log's actual content and
states what the corrected finding must say.

## Re-adjudication table

| # | Earlier finding | Adjudication | Note |
|---|---|---|---|
| A-01 | "calculated printed 3× = librepo log artefact, one digest" | **CONFIRMED** | Format is `<hash>(sha512) ×3`; one value. |
| A-02 | "identical hash across 25 mirrors proves the hashed bytes are not from the network — cached locally" | **WRONG — invalid inference** | Mirrors sync from one Fedora compose; byte-identical repomd.xml is expected. Identical calculated hash is the null hypothesis, not evidence of caching. The observation only shows the mirror fleet agrees with itself. |
| A-03 | Root cause: stale local metalink/cache | **PLAUSIBLE, UNPROVEN** | Coherent narrative, unclosed L-06 and L-09 anomalies, no direct test. |
| A-04 | D1 mirror path inconsistencies "not causal, no action" | **PARTIAL** | siue's layout is correct, not an inconsistency. RIT doubled path needs one live check. |
| A-05 | D2 HTTP/HTTPS identical | **VALID** | Weak but directionally useful (shared proxy caveat). |
| A-06 | D3 PII: user path + schedule filename | **VALID and understated** | The manual body carries far more. |
| A-07 | D4 no GPG failures | **VALID** | Checksum failure precedes signature evaluation. |
| A-08 | D5 progress lines | **VALID** | Terminal artefacts. |
| A-09 | E1 `sudo dnf clean all` + `rm -rf /var/cache/dnf /var/cache/libdnf5` | **REDUNDANT** | On Fedora 41+ (dnf5 default), `dnf clean all` covers the cache; the `rm -rf` pair adds nothing and the `libdnf5` path must be verified against the actual stack. |
| A-10 | E2 `rm -rf /var/cache/dnf/*.meta` | **LIKELY WRONG GLOB** | libdnf metalink cache files are not `*.meta`. `dnf clean all` / `makecache --refresh` is the correct path. |
| A-11 | E3 `--setopt=repo_zdump=False --setopt=*.zchunk=False` | **PARTLY CORRECTED** | See below. |
| A-12 | Outcome | **RESOLVED ELSEWHERE** | The Win11 manual §F.3.3 records the actual repair: `sudo dnf clean metadata && sudo dnf makecache --refresh && sudo dnf upgrade -y`, completed with `Complete!`, history id 3. The audit's E3 was never used. |

## A-02 · The invalid inference — what the earlier audit said and why it's wrong

**Earlier claim:** "identical hash across 25 mirrors proves the hashed bytes are not from the network — cached locally."

**Why it is invalid:**

1. Fedora mirrors synchronise from a single compose. A single compose publishes one `repomd.xml` with one checksum. Every mirror that has synced to that compose serves byte-identical content.
2. The observation "all mirrors return the same calculated digest" is therefore the **expected** observation under two scenarios:
   - H1 — the client's cached `repomd.xml` expectations are stale relative to the current compose.
   - H2 — the mirror fleet is mid-sync between two composes.
   Both H1 and H2 predict byte-identical responses across synced mirrors. Neither is ruled out by the observation.
3. The observation is only informative if the mirrors were expected to differ. They are not. Fedora's design intends them to agree.

**The corrected finding must say:**

> The identical calculated digest across mirrors is consistent with the client serving a stale expectation against a single current compose (H1), or with the client hitting the mirror fleet mid-sync (H2). It is not evidence for either. A direct test — fetch one `repomd.xml`, hash it, compare — is required to distinguish them. Without that test, no causal statement is claimed.

**Verdict:** earlier B2 row must not ship as written. The direct test in §03 is necessary evidence, but the release-QC run matched `Calculated` and did not distinguish H1/H2; the causal claim remains unproven.

## A-11 · dnf options — the fabricated one

**Earlier flag:** `--setopt=repo_zdump=False --setopt=*.zchunk=False`.

**The corrections:**

- **`repo_zdump`** — not a dnf option. It does not exist in dnf configuration. It is not in any dnf release. **Remove from the record.** A fabricated option in an audit is worse than a wrong one, because it is unfalsifiable: a reader who searches for it finds nothing and cannot tell whether the author was mistaken or the documentation incomplete.
- **`zchunk`** — a real dnf boolean (`/etc/dnf/dnf.conf`, `[main]` section, key `zchunk`). Documented as the switch for zchunk-format repo metadata and a known workaround for zchunk metadata failures (Red Hat BZs 1706321 and 1731679).
- **`*.zchunk=False`** — the `*.` scoping is malformed. `zchunk` is a main-config option, not per-repo. Correct form: `zchunk=False` in `[main]`, or `dnf --setopt=zchunk=False …`.

**Applied?** No. The flagged options were never used. The repair was `dnf clean metadata` / `makecache --refresh` / `upgrade -y`.

## A-12 · Outcome — what actually happened

The Win11 manual §F.3.3 records:

> `sudo dnf clean metadata && sudo dnf makecache --refresh && sudo dnf upgrade -y`, completed with `Complete!`, DNF history id 3.

That is the resolution. The earlier audit's proposed E3 flags were never used. The record should reflect this: the repair was effective; the causal claim was not proven at the original audit. A later release-QC direct test matched `Calculated` (see §03) and still did not establish the cause.
