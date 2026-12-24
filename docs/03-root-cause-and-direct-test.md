# Root Cause and Direct Test

## Status

**Resolution:** [PASS] — the repair worked.
**Cause:** [UNVERIFIED] — unresolved. The release-QC direct test (24 December 2026, 15:12 UTC) matched `Calculated` only; see the result below.

## The repair that worked

```bash
sudo dnf clean metadata
sudo dnf makecache --refresh
sudo dnf upgrade -y
```

Completed with `Complete!`, DNF history id 3. Recorded in Win11 manual §F.3.3 (24 Dec 2026).

## The two hypotheses

### H1 — Stale local expectations

Cached repodata held checksums from a different compose than the one the mirrors were serving.

**Predicts:** the direct fetch of `repomd.xml` matches none of the three recorded `Expected` values.

**Implies:** the cached expectations were stale; `dnf clean metadata` was the correct fix.

### H2 — Mid-sync mirrors

The mirror fleet was between two composes during the window; some mirrors served old, some new.

**Predicts:** the direct fetch matches one of the three recorded `Expected` values — that row was current at the moment the log was captured.

**Implies:** the client's expectations were current for one compose; the fleet disagreed with itself during the capture window.

## What neither hypothesis predicts

- **The three distinct `Expected:` values in one entry.** L-06 is a log anomaly. No metalink entry carries three sha512 digests for one file. This is unresolved independently of H1/H2.
- **The `.zck` 404s after the checksum failures.** L-09 is a sequencing anomaly. dnf cannot request `.zck` hrefs without a verified `repomd.xml`. This is also unresolved.

## The direct test

Fetch one current `repomd.xml` from a mirror that participated in the failure and hash it. Compare against the four recorded values (`Calculated` and three `Expected`). Case-insensitive comparison — `Get-FileHash` prints uppercase, the record is lowercase.

**Scripts:**

- Windows PowerShell: `scripts/repomd-direct-test.ps1`
- WSL / bash: `scripts/repomd-direct-test.sh`

**Recorded values (for reference; these may all be stale now):**

```text
Calculated (sha512, 128 hex):
dc84ad28ecba8f44620e303bd959a60dd07408391b15eccdaa060ac4c4bfb5143
de7344d50dec3bd73637df87b1f27b8f01424ab1c3a87fd9c3c9c06993a407d

Expected #1 (sha512, 128 hex):
0817c0e33f9b979d1f4d03b8501e1bc410ec4d5379465fc75752f970c5278aee
1e9a1b82cf4795d59e130e5949422b033cf3f1853a942d6071231878d7b10873

Expected #2 (sha512, 128 hex):
54d2ef3328ce80c18e5d871925596516684f03aaf41357805e0258b5141448eaa
fed3ecf2417bd7ff0c0798e93425563d7dfcdef9cc2524c1a067c9a4300ff91

Expected #3 (sha512, 128 hex):
17c6577e379b8d0bd0a0754fbab201de57420fb262d2075b42f07c06534b7eb0
3126a9fe3eab9363a7cdededaaba5b851caa1259838afd7d098d78a57d3acd51
```

## Release-QC direct-test result — 24 December 2026, 15:12 UTC (post-capture)

Both `scripts/repomd-direct-test.ps1` (Windows PowerShell 5.1) and
`scripts/repomd-direct-test.sh` (WSL Ubuntu) were run during release QC on
24 December 2026 at **15:12:47 UTC**. Both fetched:

`https://fedora.mirror.constant.com/fedora/linux/updates/44/Everything/x86_64/repodata/repomd.xml`

- **Fetched file:** 7,058 bytes
- **SHA-512:** `dc84ad28ecba8f44620e303bd959a60dd07408391b15eccdaa060ac4c4bfb5143de7344d50dec3bd73637df87b1f27b8f01424ab1c3a87fd9c3c9c06993a407d`
- **Result:** `MATCHES: Calculated`; none of the three `Expected` values matched.

This is a **new, post-capture observation**, not part of the original 26-page log.
It shows that the current mirror content equals the bytes the failing client
downloaded. It is compatible with H1 (stale local expectations); it does not rule
out H2 (a mid-sync fleet at capture). It does not resolve L-06 or L-09 and does not
prove a root cause. **Cause remains `[UNVERIFIED]`.**

The conditional guidance below was written before this test was run. The test has now
been executed and recorded; the epistemic position is unchanged: do not infer a cause
beyond the evidence.

## Interpretation

| Outcome | Meaning |
|---|---|
| Equals one of the three `Expected` values | That row was current at capture; the others were stale |
| Equals neither `Expected` nor `Calculated` | The capture's expectations do not describe current content |
| Equals `Calculated` | Current content is the same bytes the failing client downloaded |
| Fetch fails | Record status code and host; do not conclude a root cause |

## Limitations

1. **The compose may have moved on.** If Fedora 44's Updates compose has been refreshed since 24 Dec 2026, the current `repomd.xml` will differ from all four recorded values. In that case, the test tells us the current state but not what was true during the capture window. H1 and H2 remain unresolved.
2. **Fedora archives recent composes.** `archives.fedoraproject.org` may have the compose that matches one of the recorded values. If the direct test against a current mirror returns no match, try the archive. Note the archive URL is not guaranteed for the current release.
3. **The URL used is one mirror.** `fedora.mirror.constant.com` is a good representative but not authoritative. Run the test against 2–3 mirrors to corroborate. If any mirror returns a hash matching one of the recorded values, that mirror was serving a compatible compose.
4. **This test does not explain L-06 or L-09.** Those are independent anomalies requiring separate investigation (metalink structure, dnf version banner, command line).

## What the test cannot do

- **Retroactively determine what the client had cached.** The client-side cache state at capture is not observable from the current network.
- **Resolve the three-expected-values anomaly.** That is a property of the log, not of Fedora infrastructure.
- **Establish whether a MITM was involved.** The HTTP/HTTPS identical observation (L-13) is weak evidence; the direct test does not address it.

## If the direct test is not run

The original audit did not run the direct test. The release-QC test has now been run and matched `Calculated`; the same caution still applies. The corrected finding in §02 stands:

> The identical calculated digest across mirrors is consistent with H1 (stale local expectations) or H2 (mid-sync mirrors). It is not evidence for either. A direct test was not run; no cause is claimed.

That is the honest position. It is not a failure. It is the correct statement of what the log can and cannot establish.
