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
echo "Select partitioning mode:"
echo "  1) Preserve /home — format ONLY an existing root partition (recommended for bare-metal)"
echo "  2) Wipe whole disk — create fresh GPT + ESP + root (recommended for VM / blank disk)"
read -r -p "Mode [1/2]: " MODE_CHOICE

HOME_PART=""

case "${MODE_CHOICE}" in
  1)
    echo
    echo "=== Available Partitions ==="
    lsblk -p -o NAME,SIZE,FSTYPE,LABEL,PARTLABEL,MOUNTPOINT
    echo

    read -r -p "Enter existing ROOT partition to format (e.g. /dev/nvme0n1p2): " ROOT_PART
    if [ ! -b "${ROOT_PART}" ]; then
      echo "Error: '${ROOT_PART}' is not a valid block device." >&2
      exit 1
    fi

    read -r -p "Enter existing EFI/boot partition (e.g. /dev/nvme0n1p1): " BOOT_PART
    if [ ! -b "${BOOT_PART}" ]; then
      echo "Error: '${BOOT_PART}' is not a valid block device." >&2
      exit 1
    fi

    read -r -p "Enter existing /home partition to KEEP untouched (leave blank if none): " HOME_PART
    if [ -n "${HOME_PART}" ]; then
      if [ ! -b "${HOME_PART}" ]; then
        echo "Error: '${HOME_PART}' is not a valid block device." >&2
        exit 1
      fi
      if [ "${HOME_PART}" = "${ROOT_PART}" ] || [ "${HOME_PART}" = "${BOOT_PART}" ]; then
        echo "Error: /home partition cannot be the same as root or boot." >&2
        exit 1
      fi
    fi

    read -r -p "Format EFI/boot partition ${BOOT_PART} as FAT32? [y/N]: " FORMAT_BOOT

    echo
    echo "Summary:"
    echo "  ROOT (WILL BE FORMATTED ext4): ${ROOT_PART}"
    if [[ "${FORMAT_BOOT}" =~ ^[Yy]$ ]]; then
      echo "  BOOT (WILL BE FORMATTED FAT32): ${BOOT_PART}"
    else
      echo "  BOOT (kept intact): ${BOOT_PART}"
    fi
    if [ -n "${HOME_PART}" ]; then
      echo "  HOME (UNTOUCHED, mounted at /mnt/home): ${HOME_PART}"
    fi
    echo
    read -r -p "Type 'FORMAT ${ROOT_PART}' to confirm: " CONFIRM
    if [ "${CONFIRM}" != "FORMAT ${ROOT_PART}" ]; then
      echo "Aborted."
      exit 1
    fi

    if [[ "${FORMAT_BOOT}" =~ ^[Yy]$ ]]; then
      echo "=== Formatting ${BOOT_PART} (FAT32) ==="
      mkfs.fat -F 32 -n BOOT "${BOOT_PART}"
    fi

    echo "=== Formatting ${ROOT_PART} (ext4) — /home is NOT touched ==="
    mkfs.ext4 -F -L nixos "${ROOT_PART}"
    udevadm settle
    ;;

  2)
    echo
    echo "=== Available Disks ==="
    lsblk -d -p -o NAME,SIZE,MODEL,TRAN
    echo

    read -r -p "Enter target disk to WIPE (e.g. /dev/vda, /dev/sda, /dev/nvme0n1): " DISK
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
    ;;

  *)
    echo "Error: invalid mode '${MODE_CHOICE}'." >&2
    exit 1
    ;;
esac

echo "=== Mounting filesystems to /mnt ==="
mount -t ext4 "${ROOT_PART}" /mnt
mkdir -p /mnt/boot
mount -t vfat -o umask=077 "${BOOT_PART}" /mnt/boot

if [ -n "${HOME_PART}" ]; then
  mkdir -p /mnt/home
  mount "${HOME_PART}" /mnt/home
fi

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
