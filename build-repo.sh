#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

# If dpkg-scanpackages is available and there are .deb files, rebuild Packages
if compgen -G "debs/*.deb" > /dev/null; then
  if command -v dpkg-scanpackages > /dev/null; then
    dpkg-scanpackages -m debs > Packages
  else
    echo "Warning: dpkg-scanpackages not found. Keeping existing Packages file." >&2
  fi
else
  echo "No .deb files found in debs/. Using existing Packages file."
fi

# Compress Packages index for Sileo / APT
gzip -9kf Packages
if command -v bzip2 > /dev/null; then
  bzip2 -9kf Packages
fi

# Rebuild Release checksums block cleanly (preserve header fields only)
HEADER="$(awk '/^(MD5Sum|SHA1|SHA256):/ {exit} {print}' Release)"
{
  printf "%s\n" "$HEADER"
  echo "MD5Sum:"
  for f in Packages Packages.gz Packages.bz2; do
    if [ -f "$f" ]; then
      printf " %s %d %s\n" "$(md5sum "$f" | awk '{print $1}')" "$(wc -c < "$f" | tr -d ' ')" "$f"
    fi
  done
  echo "SHA256:"
  for f in Packages Packages.gz Packages.bz2; do
    if [ -f "$f" ]; then
      printf " %s %d %s\n" "$(sha256sum "$f" | awk '{print $1}')" "$(wc -c < "$f" | tr -d ' ')" "$f"
    fi
  done
} > Release.tmp
mv Release.tmp Release

echo "Done! Updated Packages, compressed indexes, and Release checksums."
