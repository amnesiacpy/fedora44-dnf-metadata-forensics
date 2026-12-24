# Redaction Register — Placeholder-Only

Real values must not appear in this repository. Use placeholders in tracked files and
keep actual patterns in `.redaction-patterns.local`, which is gitignored.

| ID | Item class | Placeholder | Rule |
|---|---|---|---|
| R-01 | Session-panel timestamps | `<session-time>` | delete or note |
| R-02 | Personal username / host | `<HOST>\<user>` | replace |
| R-03 | WSL username | `<wsl-user>` | replace |
| R-04 | Mirror IPs (26 total) | `mirror-IP` | drop column |
| R-05 | Raw log dump | `raw log` | do not publish unredacted |
| R-06 | Filesystem paths | `%USERPROFILE%\…` or `/home/<user>/…` | replace |

Where this register and SECURITY.md differ, SECURITY.md governs.

## Not redaction candidates

- **The calculated value** (`dc84ad28…`, `de7344d5…`) — 128 hex chars, hash of public repomd.xml.
- **The three expected values** — 128 hex chars each, hashes of public file content.
- **The two `.zck` filenames** (`cb2900c6…-updateinfo.xml.zck`, `d042ef1e…-primary.xml.zck`) — 64-hex-prefixed content hashes of public zchunk files.
- **Mirror hostnames** — public infrastructure.
- **Fedora release number, repo name, path patterns** — public.

## Why the hashes are not redaction candidates

The hashes are hashes of *public* Fedora repodata files. Their combination is not
personally identifying. They do identify a specific moment in Fedora's compose history
— which is interesting forensically, but not an egress fingerprint.

If the compose has moved on since 24 Dec 2026, the hashes will be stale. That is not a
redaction issue. It is the reason the direct test exists.
