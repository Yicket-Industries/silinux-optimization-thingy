#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
src=${1:-/sources/linux-7.1.8}
profile=${2:-aggressive}
case "$profile" in balanced|aggressive|extreme) ;; *) echo "Unknown profile" >&2; exit 2;; esac
cd "$src"
[[ -f Makefile && -x scripts/config && -f .config ]] || { echo "Kernel source or .config missing"; exit 1; }
backup=$(mktemp "$PWD/.config.backup.XXXXXX")
cp .config "$backup"
ok=0
trap 'if [[ $ok == 0 ]]; then cp "$backup" .config; echo "Restored $backup" >&2; fi' EXIT
apply() {
  while read -r sym value rest; do
    [[ -z "$sym" || "$sym" == \#* ]] && continue
    case "$value" in y) scripts/config -e "$sym";; m) scripts/config -m "$sym";; n) scripts/config -d "$sym";; *) scripts/config --set-val "$sym" "$value";; esac
  done < "$repo/profiles/$1.conf"
}
apply balanced
if [[ $profile != balanced ]]; then apply aggressive; fi
if [[ $profile == extreme ]]; then apply extreme; fi
scripts/config --set-str LOCALVERSION "-siLinux-$profile"
scripts/config -d LOCALVERSION_AUTO
make olddefconfig
bash "$repo/scripts/verify.sh" .config "$repo/configs/original.config"
# Report Kconfig overrides rather than assuming all changes took effect.
for p in balanced aggressive extreme; do
  while read -r sym value rest; do
    [[ -z "$sym" || "$sym" == \#* ]] && continue
    if [[ $value == n ]]; then
      grep -Eq "^CONFIG_$sym=(y|m)$" .config && echo "Override: $sym remains enabled"
    else
      grep -qx "CONFIG_$sym=$value" .config || echo "Override: $sym != $value"
    fi
  done < "$repo/profiles/$p.conf"
  [[ $p == "$profile" ]] && break
done
scripts/diffconfig "$backup" .config
ok=1
echo "Backup: $backup"
echo "Configuration ready; no build or installation performed."
