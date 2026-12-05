#!/usr/bin/env bash
# Download the official SRB2 game data that matches this source tree and
# unpack the files the iOS app bundles.
#
#   ios/fetch-assets.sh <output-dir>
#
# Source: the official Sonic Team Junior release on GitHub
#   https://github.com/STJr/SRB2/releases/tag/SRB2_release_2.2.15
set -euo pipefail

OUT="${1:?usage: fetch-assets.sh <output-dir>}"
SRB2_ASSETS_TAG="${SRB2_ASSETS_TAG:-SRB2_release_2.2.15}"
SRB2_ASSETS_ZIP="${SRB2_ASSETS_ZIP:-SRB2-v2215-Full.zip}"
URL="https://github.com/STJr/SRB2/releases/download/${SRB2_ASSETS_TAG}/${SRB2_ASSETS_ZIP}"

mkdir -p "$OUT"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "==> downloading $URL"
curl -fL --retry 3 -o "$TMP/full.zip" "$URL"
unzip -o -j "$TMP/full.zip" srb2.pk3 zones.pk3 characters.pk3 music.pk3 \
	LICENSE.txt LICENSE-3RD-PARTY.txt -d "$OUT"

# Same hashes the engine checks (src/config.h.in)
cat > "$TMP/md5.txt" <<'SUMS'
3182ce524acc2072ddaa81acf4b6a9aa  srb2.pk3
88ff4c300851ccdb0406698eadd89907  zones.pk3
5c5936b8a690e007c0939bd0785a41fb  characters.pk3
SUMS
(
	cd "$OUT"
	while read -r sum file; do
		got="$(md5 -q "$file" 2>/dev/null || md5sum "$file" | cut -d' ' -f1)"
		if [[ "$got" != "$sum" ]]; then
			echo "MD5 mismatch for $file: got $got, expected $sum" >&2
			exit 1
		fi
	done < "$TMP/md5.txt"
)
echo "==> assets ready in $OUT"
ls -l "$OUT"
