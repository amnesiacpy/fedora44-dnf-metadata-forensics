#!/usr/bin/env bash
# Direct test for the Fedora 44 dnf metadata failure.
# Fetch repomd.xml, hash it (SHA-512), compare against recorded values.
#
# Usage:
#   ./repomd-direct-test.sh
#   ./repomd-direct-test.sh "https://dl.fedoraproject.org/pub/fedora/linux/updates/44/Everything/x86_64/repodata"
#
# Interpretation:
#   - Matches one Expected: that row was current at capture; others stale
#   - Matches Calculated: current content = failing client's bytes
#   - Matches nothing: all recorded expectations are stale (compose moved on)
#   - Fetch fails: record status and host; do not conclude root cause

set -euo pipefail

MIRROR_URL="${1:-https://fedora.mirror.constant.com/fedora/linux/updates/44/Everything/x86_64/repodata}"
OUT="repomd.xml"

declare -A RECORDED=(
  [Calculated]="dc84ad28ecba8f44620e303bd959a60dd07408391b15eccdaa060ac4c4bfb5143de7344d50dec3bd73637df87b1f27b8f01424ab1c3a87fd9c3c9c06993a407d"
  [Expected1]="0817c0e33f9b979d1f4d03b8501e1bc410ec4d5379465fc75752f970c5278aee1e9a1b82cf4795d59e130e5949422b033cf3f1853a942d6071231878d7b10873"
  [Expected2]="54d2ef3328ce80c18e5d871925596516684f03aaf41357805e0258b5141448eaafed3ecf2417bd7ff0c0798e93425563d7dfcdef9cc2524c1a067c9a4300ff91"
  [Expected3]="17c6577e379b8d0bd0a0754fbab201de57420fb262d2075b42f07c06534b7eb03126a9fe3eab9363a7cdededaaba5b851caa1259838afd7d098d78a57d3acd51"
)

URL="${MIRROR_URL}/repomd.xml"
echo "Fetching: $URL"

if ! curl -fsSL "$URL" -o "$OUT"; then
  echo "Fetch failed" >&2
  exit 1
fi

HASH=$(sha512sum "$OUT" | awk '{print $1}' | tr 'A-F' 'a-f')
echo "SHA-512: $HASH"

MATCHES=()
for key in "${!RECORDED[@]}"; do
  if [ "$HASH" = "${RECORDED[$key]}" ]; then
    MATCHES+=("$key")
  fi
done

if [ ${#MATCHES[@]} -gt 0 ]; then
  echo "MATCHES: ${MATCHES[*]}"
  echo ""
  echo "Interpretation:"
  if [[ " ${MATCHES[*]} " == *" Calculated "* ]]; then
    echo "  - Current content = failing client's bytes. Record this."
  elif [[ " ${MATCHES[*]} " == *" Expected"* ]]; then
    echo "  - One Expected row was current at capture; others stale."
  fi
else
  echo "NO MATCH against any recorded value."
  echo ""
  echo "Interpretation:"
  echo "  - All recorded expectations are stale. The compose has moved on."
  echo "  - Cannot distinguish H1 from H2 with this test alone."
  echo "  - Record this result. Do not conclude a root cause."
fi

echo ""
echo "Record the full output in your evidence log. Delete $OUT when done."
