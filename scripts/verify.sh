#!/usr/bin/env bash
set -euo pipefail
cfg=${1:?config path required}
base=${2:?baseline path required}
for s in EXT4_FS BLK_DEV_NVME EFI EFI_PARTITION PCI DEVTMPFS DEVTMPFS_MOUNT MODULES CGROUPS BPF_SYSCALL NET INET UNIX TMPFS PROC_FS SYSFS VT VT_CONSOLE DRM_I915 CPU_MITIGATIONS SECURITY; do
  grep -qx "CONFIG_$s=y" "$cfg" || { echo "Required setting missing: $s" >&2; exit 1; }
done
# Preserve original security options and important device support.
while IFS= read -r line; do
  grep -Fxq "$line" "$cfg" || { echo "Protected setting changed: $line" >&2; exit 1; }
done < <(grep -E '^CONFIG_(MITIGATION_[A-Z0-9_]+|SECURITY(_[A-Z0-9_]+)?|SLAB_FREELIST_[A-Z0-9_]+|STRICT_(KERNEL|MODULE)_RWX|MT7921E|R8169|DRM_NOUVEAU|CFG80211|MAC80211|BT|USB_STORAGE|SATA_AHCI|SND_HDA_INTEL|BTRFS_FS|VFAT_FS|FUSE_FS|IKCONFIG_PROC|KVM_INTEL|IOMMU_SUPPORT|INTEL_IOMMU|AUDIT|SECCOMP(_FILTER)?|NAMESPACES|CGROUP_BPF)=(y|m)$' "$base")
echo "Configuration checks passed (not a boot test)."
