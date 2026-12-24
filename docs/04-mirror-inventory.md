# Mirror Inventory — 26 Hosts

## Redaction note

**Hostnames are public infrastructure.** **IPs are dropped.** The combination of 26
mirror IPs plus a timestamp would be an egress fingerprint. The hostnames alone
identify the fleet, not the operator.

## Hosts (paths retained)

| Host | Path form |
|---|---|
| solidrock.mm.fcix.net | /fedora/linux/… |
| coresite-atl.mm.fcix.net | /fedora/linux/… |
| ix-denver.mm.fcix.net | /fedora/linux/… |
| ohioix.mm.fcix.net | /fedora/linux/… |
| mirror.servaxnet.com | /fedora/linux/… |
| ftp2.osuosl.org | /pub/fedora/linux/… |
| mirror.fcix.net | /fedora/linux/… |
| fedora.mirror.constant.com | /fedora/linux/… |
| pubmirror1.math.uh.edu | /fedora-buffet/fedora/linux/… |
| pubmirror2.math.uh.edu | /fedora-buffet/fedora/linux/… |
| cofractal-sea.mm.fcix.net | /fedora/linux/… |
| southfront.mm.fcix.net | /fedora/linux/… |
| nocix.mm.fcix.net | /fedora/linux/… |
| mirror.math.princeton.edu | /pub/fedora/linux/… |
| coresite.mm.fcix.net | /fedora/linux/… |
| nnenix.mm.fcix.net | /fedora/linux/… |
| mirror.cs.siue.edu | /fedora/updates/… (no `linux`) |
| mirror.cs.princeton.edu | /pub/mirrors/fedora/linux/… |
| forksystems.mm.fcix.net | /fedora/linux/… |
| mirrors.rc.rit.edu | /fedora/fedora/linux/… |
| volico.mm.fcix.net | /fedora/linux/… |
| paducahix.mm.fcix.net | /fedora/linux/… |
| codingflyboy.mm.fcix.net | /fedora/linux/… |
| fedora-mirror-atl.gigsouth.com | /pub/fedora/linux/… |
| veronanetworks.mm.fcix.net | /fedora/linux/… |
| irltoolkit.mm.fcix.net | /fedora/linux/… |

## Notes

- **`mirror.cs.siue.edu/fedora/updates/…`** — some mirrors publish without the `linux` segment. Legitimate layout, not an error. [PASS].
- **`mirrors.rc.rit.edu/fedora/fedora/linux/…`** — doubled segment would normally 404; nevertheless returned content with the same calculated hash. Plausible as a real alias. Needs one live check. [UNVERIFIED].
- **26 hosts** — the fleet is dominated by the fcix mirror network (mm.fcix.net hosts) with university and OSUOSL mirrors filling out the set. This is a normal Fedora mirror fleet composition.
