#!/usr/bin/env bash
set -euo pipefail

# Compare live system packages/Flatpaks against voyager-arch manifest files.
# Shows:
#   + Installed on host, missing from repo (add to manifest or uninstall)
#   - Listed in repo, not explicitly installed on host

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRIFT=0

diff_section() {
  local title="$1"
  local live_cmd="$2"
  local manifest="$3"

  local live_list repo_list extra missing
  live_list="$(eval "$live_cmd" | sort -u)"
  repo_list="$(grep -vE '^\s*(#|$)' "$manifest" | sort -u || true)"

  extra="$(comm -23 <(printf '%s\n' "$live_list" | sed '/^$/d') <(printf '%s\n' "$repo_list" | sed '/^$/d'))"
  missing="$(comm -13 <(printf '%s\n' "$live_list" | sed '/^$/d') <(printf '%s\n' "$repo_list" | sed '/^$/d'))"

  echo "==> $title ($(basename "$manifest"))"
  if [[ -z "$extra" && -z "$missing" ]]; then
    echo "    In sync."
    return
  fi

  DRIFT=1
  if [[ -n "$extra" ]]; then
    echo "  + On host, NOT in repo:"
    printf '%s\n' "$extra" | sed 's/^/      /'
  fi
  if [[ -n "$missing" ]]; then
    echo "  - In repo, NOT explicitly installed on host:"
    printf '%s\n' "$missing" | sed 's/^/      /'
  fi
}

diff_section "Native packages" "pacman -Qenq" "$REPO_DIR/packages-native.txt"
diff_section "AUR / foreign packages" "pacman -Qemq || true" "$REPO_DIR/packages-aur.txt"

if command -v flatpak &>/dev/null; then
  diff_section "User Flatpaks" "{ flatpak list --user --app --columns=application 2>/dev/null || true; flatpak list --user --runtime --columns=application 2>/dev/null | grep '^org\.gtk\.Gtk3theme\.' || true; }" "$REPO_DIR/flatpaks-user.txt"
else
  echo "==> User Flatpaks (flatpak not installed; skipping)"
fi

exit "$DRIFT"
