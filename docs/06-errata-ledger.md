# Errata Ledger Template

| ID | Section | Earlier text (short) | Corrected text (short) | Date | Reason | Verified |
|---|---|---|---|---|---|---|
| A-02 | Audit finding B2 | Identical hash proves caching | Null hypothesis; no proof | 24 Dec 2026 | Invalid inference | [ ] |
| A-11 | E3 flags | `--setopt=repo_zdump=False` | Fabricated option; remove | 24 Dec 2026 | Fabricated | [ ] |
| A-11 | E3 flags | `--setopt=*.zchunk=False` | `zchunk=False` in `[main]` | 24 Dec 2026 | Malformed scoping | [ ] |
| A-09 | E1 cleanup | `rm -rf /var/cache/dnf /var/cache/libdnf5` | `dnf clean all` only | 24 Dec 2026 | Redundant | [ ] |
| A-10 | E2 glob | `rm -rf /var/cache/dnf/*.meta` | Delete; use clean/makecache | 24 Dec 2026 | Wrong glob | [ ] |
| A-12 | Outcome | Proposed E3 unused | `dnf clean metadata / makecache / upgrade` | 24 Dec 2026 | Actual resolution | [ ] |

Add one row per correction applied. The Verified column is initialled only after the
correction is confirmed in the assembled register.
