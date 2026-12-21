#!/usr/bin/env bash
set -euo pipefail

# The LuCI package comes from the existing ImmortalWrt feed. Pin the
# separately distributed official ARM64 Meta core.
core_rev=b39bb7f427773b2058e2458b05d2903165150a09
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

curl -fLsS --retry 3 --max-time 90 \
  "https://raw.githubusercontent.com/vernesong/OpenClash/$core_rev/master/meta/clash-linux-arm64.tar.gz" \
  -o "$scratch/core.tar.gz"
printf '%s  %s\n' \
  aae510c46001b8784b1480be94c3c740db9b387e5419604abaafa4189cd99c6d "$scratch/core.tar.gz" | sha256sum -c -

# Use the rootfs overlay so package stripping cannot modify the prebuilt core.
core=files/etc/openclash/core/clash_meta
mkdir -p "$(dirname "$core")"
tar -xOzf "$scratch/core.tar.gz" clash > "$core"
chmod 0755 "$core"
file "$core" | grep -E 'ELF 64-bit LSB executable, ARM aarch64.*statically linked'