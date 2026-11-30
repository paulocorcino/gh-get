#!/bin/sh
# Installs the latest gh-get release for Linux or macOS.
# Usage: curl -fsSL https://raw.githubusercontent.com/paulocorcino/gh-get/main/scripts/install.sh | sh
set -eu

base="https://github.com/paulocorcino/gh-get/releases/latest/download"

os=$(uname -s | tr '[:upper:]' '[:lower:]')
case "$os" in
linux | darwin) ;;
*)
  echo "gh-get: unsupported OS: $os" >&2
  exit 1
  ;;
esac

case "$(uname -m)" in
x86_64 | amd64) arch=amd64 ;;
aarch64 | arm64) arch=arm64 ;;
*)
  echo "gh-get: unsupported architecture: $(uname -m)" >&2
  exit 1
  ;;
esac

asset="gh-get_${os}_${arch}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/$asset" "$base/$asset"
curl -fsSL -o "$tmp/checksums.txt" "$base/checksums.txt"

want=$(awk -v f="$asset" '$2 == f { print $1 }' "$tmp/checksums.txt")
if command -v sha256sum >/dev/null 2>&1; then
  got=$(sha256sum "$tmp/$asset" | awk '{ print $1 }')
else
  got=$(shasum -a 256 "$tmp/$asset" | awk '{ print $1 }')
fi
if [ -z "$want" ] || [ "$want" != "$got" ]; then
  echo "gh-get: checksum mismatch for $asset" >&2
  exit 1
fi

chmod +x "$tmp/$asset"
"$tmp/$asset" --install "$@"
