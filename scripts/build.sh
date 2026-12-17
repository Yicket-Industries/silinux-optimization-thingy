#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "${1:-/sources/linux-7.1.8}"
bash "$repo/scripts/verify.sh" .config "$repo/configs/original.config"
release=$(make -s kernelrelease)
case "$release" in *-siLinux-balanced|*-siLinux-aggressive|*-siLinux-extreme) ;; *) echo "Unexpected release: $release"; exit 1;; esac
make -j"${JOBS:-$(nproc)}"
echo "Built $release. No files installed to /boot or /lib/modules."
