#!/usr/bin/env bash
# Automated NixOS bootstrap installer for rendarth/nixos (voyager / voyager-vm).
# Designed to be run as root from the NixOS Minimal ISO.
set -euo pipefail

REPO_URL="https://github.com/rendarth/nixos.git"

if [ "${EUID}" -ne 0 ]; then
  echo "Error: please run this script as root (e.g. sudo bash install.sh)." >&2
  exit 1
fi

# Minimal ISO does not include git or parted by default; re-exec inside nix-shell if needed.
if ! command -v git >/dev/null 2>&1 || ! command -v parted >/dev/null 2>&1; then
  echo "Installing temporary dependencies (git, parted) via nix-shell..."
  exec nix-shell -p git parted --run "bash $(printf '%q' "$0") $(printf '%q ' "$@")"
fi

echo "=== Available Disks ==="
lsblk -d -p -o NAME,SIZE,MODEL,TRAN
echo

read -r -p "Enter target disk (e.g. /dev/vda, /dev/sda, /dev/nvme0n1): " DISK
if [ ! -b "${DISK}" ]; then
  echo "Error: '${DISK}' is not a valid block device." >&2
  exit 1
fi

echo
echo "WARNING: ALL DATA ON ${DISK} WILL BE PERMANENTLY ERASED!"
read -r -p "Type 'WIPE ${DISK}' to confirm: " CONFIRM
if [ "${CONFIRM}" != "WIPE ${DISK}" ]; then
  echo "Aborted."
  exit 1
fi

# Handle partition naming for NVMe/MMC (/dev/nvme0n1p1) vs VirtIO/SATA (/dev/vda1, /dev/sda1)
if [[ "${DISK}" =~ [0-9]$ ]]; then
  PART_PREFIX="${DISK}p"
else
  PART_PREFIX="${DISK}"
fi
BOOT_PART="${PART_PREFIX}1"
ROOT_PART="${PART_PREFIX}2"

echo
echo "Select NixOS host profile:"
echo "  1) voyager    (bare-metal ASUS ROG NUC14SRK — NVIDIA, Ollama, Duo)"
echo "  2) voyager-vm (QEMU/KVM VM — no NVIDIA, no Ollama, no Duo)"
read -r -p "Choice [1/2]: " HOST_CHOICE
case "${HOST_CHOICE}" in
  1|voyager)
    HOST="voyager"
    ;;
  2|voyager-vm)
    HOST="voyager-vm"
    ;;
  *)
    echo "Error: invalid selection '${HOST_CHOICE}'." >&2
    exit 1
    ;;
esac

echo
echo "=== Partitioning ${DISK} (GPT: 512MiB ESP + ext4 root) ==="
parted -s "${DISK}" -- mklabel gpt
parted -s "${DISK}" -- mkpart ESP fat32 1MiB 513MiB
parted -s "${DISK}" -- set 1 esp on
parted -s "${DISK}" -- mkpart root ext4 513MiB 100%

partprobe "${DISK}"
udevadm settle

echo "=== Formatting ${BOOT_PART} (FAT32) and ${ROOT_PART} (ext4) ==="
mkfs.fat -F 32 -n BOOT "${BOOT_PART}"
mkfs.ext4 -F -L nixos "${ROOT_PART}"
udevadm settle

echo "=== Mounting filesystems to /mnt ==="
mount -t ext4 "${ROOT_PART}" /mnt
mkdir -p /mnt/boot
mount -t vfat -o umask=077 "${BOOT_PART}" /mnt/boot

echo "=== Generating hardware configuration ==="
nixos-generate-config --root /mnt
TMP_HW="$(mktemp)"
cp /mnt/etc/nixos/hardware-configuration.nix "${TMP_HW}"

echo "=== Cloning ${REPO_URL} into /mnt/etc/nixos ==="
rm -rf /mnt/etc/nixos
git clone "${REPO_URL}" /mnt/etc/nixos

HW_DEST="/mnt/etc/nixos/hosts/${HOST}/hardware-configuration.nix"
cp "${TMP_HW}" "${HW_DEST}"
rm -f "${TMP_HW}"
git -C /mnt/etc/nixos add "hosts/${HOST}/hardware-configuration.nix"

echo "=== Installing NixOS (.#${HOST}) ==="
NIX_CONFIG="experimental-features = nix-command flakes" \
  nixos-install --flake "/mnt/etc/nixos#${HOST}"

echo "=== Setting password for user 'pat' ==="
nixos-enter --root /mnt -c "passwd pat"

echo
echo "Installation complete for host '${HOST}'!"
read -r -p "Reboot now? [y/N]: " REBOOT_ANS
if [[ "${REBOOT_ANS}" =~ ^[Yy]$ ]]; then
  umount -R /mnt || true
  reboot
fi
