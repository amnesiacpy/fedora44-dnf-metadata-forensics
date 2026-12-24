# Forensic Register — Every Distinct Value in the Log

## Method

The 26 pages were read exhaustively. Every distinct value is listed here. Everything
else in the log is these values restated.

## Register

### L-01 · Target object

**Value:** repo `Fedora 44 - x86_64 - Updates`; path `…/updates/44/Everything/x86_64/repodata/`.
**Status:** [PASS] — consistent across all pages.

### L-02 · Error class 1 — repomd.xml checksum mismatch

**Value:** `Downloading successful, but checksum doesn't match. Calculated: <H> (sha512) ×3 Expected: <H1> (sha512) <H2> (sha512) <H3> (sha512)`
**Scope:** present on every mirror tried, over both HTTP and HTTPS.
**Status:** [PASS] — record class confirmed.

### L-03 · Error class 2 — HTTP 404 on two zchunk files

**Values:**
- `cb2900c684ea8f7ce38e582c6f919be6c0dd467cb21e9b96941189d2ac8245ce-updateinfo.xml.zck`
- `d042ef1eef9d45b15be40c749b526ea559bb5bca652318436786e9ceebc206f8-primary.xml.zck`

Both are 64-hex-prefixed, standard Fedora zchunk content-hash naming. [PASS].

### L-04 · The calculated value (unchanged in every entry)

**Value:**

```text
dc84ad28ecba8f44620e303bd959a60dd07408391b15eccdaa060ac4c4bfb5143
de7344d50dec3bd73637df87b1f27b8f01424ab1c3a87fd9c3c9c06993a407d
```

128 hex characters. [PASS].

### L-05 · The three expected values

**Values:**

```text
0817c0e33f9b979d1f4d03b8501e1bc410ec4d5379465fc75752f970c5278aee
1e9a1b82cf4795d59e130e5949422b033cf3f1853a942d6071231878d7b10873

54d2ef3328ce80c18e5d871925596516684f03aaf41357805e0258b5141448eaa
fed3ecf2417bd7ff0c0798e93425563d7dfcdef9cc2524c1a067c9a4300ff91

17c6577e379b8d0bd0a0754fbab201de57420fb262d2075b42f07c06534b7eb0
3126a9fe3eab9363a7cdededaaba5b851caa1259838afd7d098d78a57d3acd51
```

All three are 128 hex chars, all labelled `(sha512)`. [PASS].

### L-06 · ANOMALY — three distinct sha512 expectations for one file

**Observation:** A metalink entry normally carries one checksum per hash type per file. Three different sha512 values attached to a single `repomd.xml` target has no standard provenance.
**Candidate explanations (none confirmable from the log):**
- (a) the client accumulated expectations for three distinct objects under one log line;
- (b) the metalink was corrupted;
- (c) the paste is an artefact of the log-generation path.

**Status:** [UNVERIFIED] — **OPEN / FIX.**

This anomaly sits directly under the earlier audit's root-cause claim. It must be closed before any causal statement is published.

### L-07 · Mirror inventory — 26 distinct hosts

See `docs/04-mirror-inventory.md` for the full table (hostnames only; IPs dropped).
**Status:** [PASS] — 26 hosts, 26 paths.

### L-08 · Path-variant assessment

- `mirror.cs.siue.edu/fedora/updates/…` — legitimate mirror layout, not an error.
- `mirrors.rc.rit.edu/fedora/fedora/linux/…` — doubled segment would normally 404; nevertheless returned content with the same calculated hash. Plausible as a real alias; needs one live check.
**Status:** [UNVERIFIED] — downgraded from "noise" to "unresolved minor."

### L-09 · Sequencing anomaly

**Observation:** in the raw pages the 404 block for the `.zck` hrefs appears after the `repomd.xml` checksum failures inside the same transcript. dnf cannot request a `.zck` href without having parsed a verified `repomd.xml` — the hrefs come out of `repomd.xml`'s `<data>` entries.
**Candidate explanations:** (a) the 404s were produced from a previously cached `repomd` (consistent with the stale-cache story); (b) two separate runs are interleaved in one paste.
**Status:** [UNVERIFIED] — **OPEN.**

### L-10 · Progress-bar mangling

**Observation:** `Fedora 44 - x86_64 - Updates 95% [====] | 849.0 KiB/s | 40.8 MiB | 00m02s` interleaves mid-entry; a URL is cut mid-word at `…/x86_64/repo`.
**Status:** [PASS] — terminal control artefacts, not data. INFO.

### L-11 · No timestamps, no version banner

**Observation:** Nothing in the log identifies dnf4 vs dnf5, the `--setopt` state, cache dir, or date.
**Status:** [UNVERIFIED] — this is the single largest evidentiary gap in the whole package. FIX (evidence).

### L-12 · No GPG signature failure

**Observation:** The integrity failure is at the checksum layer and happens before any signature is evaluated. GPG's silence is not evidence of good signature.
**Status:** [PASS] — correctly noted by the earlier audit.

### L-13 · HTTP and HTTPS identical

**Observation:** A per-path MITM would normally diverge across protocol. This is weak but directionally useful.
**Status:** [PASS] — with caveat: a shared transparent proxy/cache serves both.

### L-14 · Supplied quote from the same block

**Observation:** `…/veronanetworks.mm.fcix.net/…/x86_64/repo` truncated mid-line, then a checksum block. Confirms the transcript was cut by the capture path, not by the tool.
**Status:** [PASS]. INFO.

## Summary

| ID | Class | Status |
|---|---|---|
| L-01 | Target object | [PASS] |
| L-02 | Error class 1 (checksum mismatch) | [PASS] |
| L-03 | Error class 2 (404 on zchunk) | [PASS] |
| L-04 | Calculated value | [PASS] |
| L-05 | Three expected values | [PASS] |
| L-06 | **Three distinct sha512 expectations** | **[UNVERIFIED] — OPEN** |
| L-07 | 26 mirror hosts | [PASS] |
| L-08 | RIT doubled path | [UNVERIFIED] — minor |
| L-09 | **404-after-checksum sequencing** | **[UNVERIFIED] — OPEN** |
| L-10 | Progress-bar mangling | [PASS] INFO |
| L-11 | No timestamps / version banner | [UNVERIFIED] — evidence gap |
| L-12 | No GPG signature failure | [PASS] |
| L-13 | HTTP/HTTPS identical | [PASS] (weak) |
| L-14 | Truncated URL | [PASS] INFO |
