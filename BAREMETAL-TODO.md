# Bare-Metal Migration Checklist (`voyager`)

Follow these steps when moving from CachyOS/Arch to bare-metal NixOS on `voyager`.

## 1. Before Wiping CachyOS (Backups)
- [ ] Copy `~/Pictures/Wallpapers/` (including `.all/`) to external storage or NAS (not tracked in `rendarth/dotfiles`).
- [ ] Back up `/etc/duo/skey` and note your Cisco Duo `integrationKey` and `host` (`api-XXXXXXXX.duosecurity.com`).
- [ ] Back up `~/.ssh/` keys (if you plan to use SSH for `agent-library-sync` or GitHub).
- [ ] Confirm any local changes in `~/nixos` and `~/dotfiles` are pushed to GitHub.

## 2. Install NixOS (`voyager`)
Boot the NixOS Minimal ISO, connect to the internet, and run as root:
```bash
curl -fsSL https://raw.githubusercontent.com/rendarth/nixos/main/install.sh -o install.sh && bash install.sh
```
- Select **`1) voyager`** (bare-metal: NVIDIA, Ollama, Cisco Duo).

## 3. Post-Install Cleanup & Setup
- [ ] **Fix duplicate DMS shell:** Remove `exec_once = dms run` from `~/dotfiles/.config/mango/config.conf`, commit, and push `rendarth/dotfiles` (NixOS `programs.dux-shell` already starts `dms run --session` via systemd).
- [ ] **Configure Cisco Duo:**
  1. Restore `/etc/duo/skey` (`sudo chmod 600 /etc/duo/skey && sudo chown root:root /etc/duo/skey`).
  2. Fill in `integrationKey` and `host` in `/etc/nixos/modules/services.nix`.
  3. Rebuild: `sudo nixos-rebuild switch --flake /etc/nixos#voyager`.
- [ ] **Restore Wallpapers:** Copy your backed-up wallpapers into `~/Pictures/Wallpapers/` (with `.all/` for `wallpaperCarousel`).
- [ ] **Enable `agent-library-sync`:**
  - Authenticate with `gh auth login` (HTTPS), **or** restore `~/.ssh/` and set `voyager.agentLibrary.useSsh = true;` in `/etc/nixos/hosts/voyager/default.nix`.
  - Trigger sync: `systemctl --user start agent-library-sync`.
- [ ] **Verify Brave Extensions:** Open `brave://policy` and `brave://extensions` to confirm Bitwarden and SponsorBlock installed cleanly.
