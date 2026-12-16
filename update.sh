#!/usr/bin/env bash
set -euo pipefail

REPO="milind-soni/OpenMausBot"
LATEST=$(curl -s "https://api.github.com/repos/${REPO}/releases/latest")
VERSION=$(echo "$LATEST" | jq -r '.tag_name' | sed 's/^v//')

# Desktop app for Linux x86_64: the versioned AppImage asset
# (e.g. OpenMausBot-0.1.207-x86_64.AppImage)
URL=$(echo "$LATEST" | jq -r '.assets[] | select(.name | test("-x86_64\\.AppImage$")) | .browser_download_url' | head -n1)

if [ -z "$URL" ]; then
  echo "No x86_64 AppImage asset found in latest release $VERSION" >&2
  exit 1
fi

echo "Latest version: $VERSION"
echo "URL: $URL"

HASH_BASE32=$(nix-prefetch-url --type sha256 "$URL")
HASH_SRI=$(nix --extra-experimental-features nix-command hash to-sri --type sha256 "$HASH_BASE32")

cat > "$(dirname "$0")/release.json" <<EOF
{
  "version": "$VERSION",
  "url": "$URL",
  "hash": "$HASH_SRI"
}
EOF

echo "Wrote release.json (version=$VERSION, hash=$HASH_SRI)"
