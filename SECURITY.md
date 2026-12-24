# Security and Publication Safety

## Do not commit

- real usernames, hostnames, or personal session timings;
- mirror IPs — the log contains 26; the register drops them;
- session-panel timestamps — weak but linkable;
- raw log dumps containing IPs;
- `.redaction-patterns.local` and variants.

## Hashes

The SHA-512 digests (`Calculated:` and `Expected:`) in the log are hashes of **public
file content** (repomd.xml as served by Fedora mirrors). They are not secrets and are
not redaction candidates. They are, however, **time-specific**: if the Fedora compose has
moved on since 24 Dec, all four recorded values will be stale. That is a property of
the log, not a publication problem.

The three distinct `Expected:` values in one entry are a **log anomaly** (L-06). Do not
"fix" this by picking one. Keep all three and note the anomaly.

## Mirror IPs

The log lists 26 mirror hosts with resolved IPs. The register (`docs/04-mirror-inventory.md`)
keeps hostnames and drops IPs. If you publish the raw log, the generic IPv4 detector in
`scripts/check-redaction.ps1` will flag all 26 IPs as hits. Two acceptable responses:

- **Publish the redacted log.** Drop the IP column and any line showing a resolved IP.
  Keep the hostnames and the checksum blocks.
- **Do not publish the raw log.** Publish only the register and the audit. The register
  is the summary; the raw log is evidence.

Either is fine. Do not publish the log with IPs intact — the combination of 26 mirror
IPs plus a timestamp is an egress fingerprint.

## Well-known resolver IPs (allowlist)

The direct test scripts reference Fedora infrastructure. The generic IPv4 detector
allowlists the well-known public resolver set used across the three packages
(`1.1.1.1`, `8.8.8.8`, `9.9.9.9`, and neighbours). It does **not** allowlist Fedora
mirror IPs — they are the redaction target.

## Reporting

Do not open a public issue containing an identifier. Use the operator's private channel.

## Scope

This repository is documentation, forensic register, and local direct-test scripts. It
does not create, operate or administer Fedora infrastructure. The direct test fetches
one public file from a public mirror.
