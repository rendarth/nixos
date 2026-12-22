# NixOS configuration for voyager (ASUS ROG NUC14SRK)
{ pkgs, inputs, ... }:

let
  kwepaperpicker = inputs.kwepaperpicker.packages.${pkgs.stdenv.hostPlatform.system}.default;
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};

  # Chrome Web Store extension IDs to force-install in Brave.
  braveExtensions = [
    "nngceckbapebfimnlniiiahkandclblb" # Bitwarden Password Manager
    "mnjggcdmjocbbbhaepdhchncahnbgone" # SponsorBlock for YouTube
  ];

  # Switch to "git@github.com:rendarth/agent-library.git" if using SSH keys.
  agentLibraryRepo = "https://github.com/rendarth/agent-library.git";
in
{
  # ---------------------------------------------------------------------------
  # Nix & Flakes
  # ---------------------------------------------------------------------------
  # Steam, NVIDIA, Spotify, Antigravity CLI, etc.
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    extra-substituters = [ "https://nix.unom.io" ];
    extra-trusted-public-keys = [
      "punktfunk-cache-1:yhOJmHxzg6tzXpxSFzlYn6Pc6r0jHprsWqt8MZC654o="
    ];
  };

  # ---------------------------------------------------------------------------
  # Punktfunk (streaming host)
  # ---------------------------------------------------------------------------
  services.punktfunk.host = {
    enable = true;
    users = [ "pat" ];
    openFirewall = true;
    autoStart = true;
    desktopSession = true;
    gamescopeHdr = false; # skip patched gamescope build (enable only if you need HDR10 gamescope streaming)
  };
  # ---------------------------------------------------------------------------
  # Bootloader, Kernel & Swap
  # ---------------------------------------------------------------------------
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_zen;

  # Store VRAM on disk during sleep instead of RAM so there are no wake issues
  boot.kernelParams = [ "nvidia.NVreg_TemporaryFilePath=/var/tmp" ];

  # swappiness 2 tha max
  boot.kernel.sysctl = {
    "vm.swappiness" = 150;
  };

  zramSwap = {
    enable = true;
    memoryPercent = 100;
  };

  # ---------------------------------------------------------------------------
  # Filesystems & Mounts
  # ---------------------------------------------------------------------------
  # Allow non-root FUSE mounts (e.g. rclone) to use --allow-other
  programs.fuse.userAllowOther = true;

  # Secondary btrfs NVMe drives (nofail so boot never hangs if detached)
  fileSystems."/mnt/enterprise" = {
    device = "/dev/disk/by-uuid/acd47ded-b2d0-44e0-858a-034af5c4fc64";
    fsType = "btrfs";
    options = [
      "noatime"
      "compress=zstd:1"
      "ssd"
      "discard=async"
      "space_cache=v2"
      "nofail"
      "x-systemd.device-timeout=15s"
      "x-gvfs-show"
    ];
  };

  fileSystems."/mnt/rocinante" = {
    device = "/dev/disk/by-uuid/88d356af-3357-46d8-a9d6-1a917089ce66";
    fsType = "btrfs";
    options = [
      "noatime"
      "compress=zstd:1"
      "ssd"
      "discard=async"
      "space_cache=v2"
      "nofail"
      "x-systemd.device-timeout=15s"
      "x-gvfs-show"
    ];
  };

  # ---------------------------------------------------------------------------
  # Networking, Hostname & Time
  # ---------------------------------------------------------------------------
  networking.hostName = "voyager";
  time.timeZone = "America/Phoenix";

  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  services.resolved.enable = true;

  # ---------------------------------------------------------------------------
  # Graphics & Wayland
  # ---------------------------------------------------------------------------
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
    ];
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    powerManagement.enable = true;
  };

  # Enables NVIDIA CDI (--device nvidia.com/gpu=all) inside Podman/Distrobox.
  hardware.nvidia-container-toolkit.enable = true;

  # Wayland overrides for apps that default to X11.
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    GDK_BACKEND = "wayland,x11";
    QT_QPA_PLATFORM = "wayland;xcb";
  };

  # ---------------------------------------------------------------------------
  # Audio (PipeWire)
  # ---------------------------------------------------------------------------
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # Use the `pw-jack <cmd>` wrapper when JACK compatibility is needed.
    wireplumber.enable = true;
  };

  # ---------------------------------------------------------------------------
  # Desktop, WM & Shell
  # ---------------------------------------------------------------------------
  fonts = {
    packages = with pkgs; [
      nerd-fonts.iosevka
      noto-fonts-color-emoji
    ];

    fontconfig = {
      enable = true;
      defaultFonts = {
        sansSerif = [ "Iosevka Nerd Font Propo" "Iosevka Nerd Font" ];
        serif = [ "Iosevka Nerd Font Propo" "Iosevka Nerd Font" ];
        monospace = [ "Iosevka Nerd Font Mono" "Iosevka Nerd Font" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  services.displayManager.autoLogin = {
  	enable = true;
  	user = "pat";
  };
  
  programs.mango.enable = true;
  programs.dux-shell.enable = true;

  # File manager, mounting, thumbnails, and keyring auto-unlock
  programs.dconf.enable = true;
  programs.thunar.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;

  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # ---------------------------------------------------------------------------
  # Users & Shell
  # ---------------------------------------------------------------------------
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      function nixpush --description "Commit and push /etc/nixos to GitHub"
          set -l repo /etc/nixos

          if test -z (git -C $repo status --porcelain | string collect)
              echo "No changes in $repo."
              return 0
          end

          git -C $repo status --short
          read -P "Commit message: " msg

          if test -z (string trim -- "$msg")
              echo "Aborted: empty commit message."
              return 1
          end

          git -C $repo add -A
          and git -C $repo commit -m "$msg"
          and git -C $repo push
          and echo "Committed and pushed /etc/nixos to GitHub."
      end
    '';
  };
  programs.starship.enable = true;
  programs.nh = {
    enable = true;
    flake = "/etc/nixos";
  };

  # User account (set password after install with `passwd pat`)
  users.users.pat = {
    isNormalUser = true;
    description = "Pat";
    home = "/home/pat";
    shell = pkgs.fish;
    extraGroups = [ "wheel" "networkmanager" "libvirtd" "dialout" ];
  };

  # ---------------------------------------------------------------------------
  # Gaming
  # ---------------------------------------------------------------------------
  programs.steam.enable = true;
  programs.gamemode.enable = true;
  programs.gamescope.enable = true;
  services.udev.packages = [ pkgs.game-devices-udev-rules ];

  # ---------------------------------------------------------------------------
  # Containers & Virtualization
  # ---------------------------------------------------------------------------
  virtualisation.containers.enable = true;
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  # Lets non-Nix binaries from Distrobox find libraries via NIX_LD.
  programs.nix-ld.enable = true;

  # Allow rootless Podman/Distrobox (--userns=keep-id, container root = subuid 100000)
  # to traverse into container overlay storage even when /home/pat is 0700.
  systemd.tmpfiles.rules = [
    "a+ /home/pat - - - - u:100000:--x"
    "a+ /home/pat/.local - - - - u:100000:--x"
    "a+ /home/pat/.local/share/containers - - - - u:100000:--x"
    "a+ /home/pat/.local/share/containers/storage - - - - u:100000:--x"
  ];

  # KVM/QEMU
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  # ---------------------------------------------------------------------------
  # System Services & Security
  # ---------------------------------------------------------------------------
  services.fstrim.enable = true;
  hardware.bluetooth.enable = true;
  services.power-profiles-daemon.enable = true;
  systemd.oomd.enable = true;

  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };

  # Cisco Duo PAM for passwordless sudo (requires /etc/duo/skey on host)
  security.duosec = {
    pam.enable = true;
    integrationKey = "YOUR_IKEY";
    secretKeyFile = "/etc/duo/skey";
    host = "api-XXXXXXXX.duosecurity.com";
    autopush = true;
    failmode = "safe";
  };

  security.pam.services.sudo.rules.auth.duo = {
    enable = true;
    control = "sufficient";
    modulePath = "${pkgs.duo-unix}/lib/security/pam_duo.so";
    order = 11000;
  };

 
    # auto-updates - monthly for now. Maybe weekly later idk
  	system.autoUpgrade.enable = true;
  	system.autoUpgrade.dates = "monthly";
  	# automatic cleanup
  	nix.gc.automatic= true;
  	nix.gc.dates = "daily";
  	nix.gc.options = "--delete-older-than-10d";
  	nix.settings.auto-optimise-store = true;
  
  # Ollama (disabled for now)
  # services.ollama = {
  #   enable = true;
  #   package = pkgs.ollama-cuda;
  # };

  # ---------------------------------------------------------------------------
  # Flatpaks (via nix-flatpak)
  # ---------------------------------------------------------------------------
  services.flatpak = {
    enable = true;
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
      {
        name = "GeForceNOW";
        location = "https://international.download.nvidia.com/GFNLinux/flatpak/geforcenow.flatpakrepo";
      }
    ];
    packages = [
      "com.github.tchx84.Flatseal"
      {
        appId = "com.nvidia.geforcenow";
        origin = "GeForceNOW";
      }
      
      
      # Not on Flathub (install manually via .flatpak bundle from mailcraft.dev / GitHub releases)
      # "io.github.billsecond.mailcraft"
      "org.jeffvli.feishin"
      "org.gtk.Gtk3theme.adw-gtk3-dark"
      "org.gtk.Gtk3theme.Breeze"
    ];
  };

  # ---------------------------------------------------------------------------
  # Apps & Managed Policies
  # ---------------------------------------------------------------------------
  # spicetify-nix installs Spotify automatically (do not also add pkgs.spotify)
  programs.spicetify = {
    enable = true;
    spotifyPackage = pkgs.spotify.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + ''
        ln -sf /home/pat/.config/spicetify/matugen-colors.css "$out/share/spotify/Apps/xpui/matugen-colors.css"
      '';
    });
    theme = spicePkgs.themes.default // {
      injectCss = true;
      replaceColors = true;
      additionalCss = ''
        @import url("matugen-colors.css");
      '';
    };
  };

  # Brave managed policy (ExtensionInstallForcelist)
  environment.etc."brave/policies/managed/extensions.json".text = builtins.toJSON {
    ExtensionInstallForcelist = map
      (id: "${id};https://clients2.google.com/service/update2/crx")
      braveExtensions;
  };

  # ---------------------------------------------------------------------------
  # System Packages
  # ---------------------------------------------------------------------------
  environment.systemPackages = (with pkgs; [
    # Desktop & WM
    adw-gtk3
    alacritty
    capitaine-cursors
    ffmpegthumbnailer
    file-roller
    libsForQt5.qt5ct
    qt6Packages.qt6ct
    xdg-utils
    pavucontrol
    kooha

    # Daily apps
    brave-origin
    vesktop
    libreoffice
    filezilla
    qbittorrent
    obsidian

    # Dev & CLI (keep mise and whatnot in distrobox)
    vscodium
    git
    gh
    jq
    ripgrep
    rsync
    rclone
    wget
    unzip
    micro
    btop
    fastfetch
    distroshelf

    # AI
    antigravity-cli
    opencode
    voxtype
    herdr

    # Gaming
    heroic
    protontricks
    mangohud
    protonup-qt

    # Containers
    distrobox
    podman-compose
  ]) ++ [
    kwepaperpicker
  ];

  # ---------------------------------------------------------------------------
  # User Sync Services
  # ---------------------------------------------------------------------------
  # Auto-clone and link desktop dotfiles (MangoWM, DMS, Alacritty, Fish, Starship)
  systemd.user.services.dotfiles-sync = {
    description = "Clone/pull dotfiles and refresh ~/.config symlinks";
    after = [ "network-online.target" ];
    wantedBy = [ "default.target" ];
    path = with pkgs; [ bash git gh openssh coreutils ];
    serviceConfig = {
      Type = "oneshot";
    };
    script = ''
      REPO="$HOME/dotfiles"
      if [ ! -d "$REPO/.git" ]; then
        git clone https://github.com/rendarth/dotfiles.git "$REPO"
      else
        git -C "$REPO" pull --rebase --autostash || true
      fi
      # Ensure DMS wallpaper directories exist on fresh installs
      mkdir -p "$HOME/Pictures/Wallpapers/.all"
      exec bash "$REPO/bootstrap.sh"
    '';
  };

  # Auto-clone and sync shared AI skills/rules (~/AI/agent-library)
  systemd.user.services.agent-library-sync = {
    description = "Sync agent-library skills and refresh symlinks";
    after = [ "network-online.target" ];
    path = with pkgs; [ bash git gh openssh coreutils ];
    serviceConfig = {
      Type = "oneshot";
    };
    script = ''
      set -euo pipefail
      REPO="$HOME/AI/agent-library"
      REPO_URL="${agentLibraryRepo}"

      if [ ! -d "$REPO/.git" ]; then
        mkdir -p "$HOME/AI"
        if ! GIT_TERMINAL_PROMPT=0 git clone "$REPO_URL" "$REPO"; then
          echo "agent-library-sync: skipping clone ($REPO_URL) — Git credentials or SSH key not configured yet."
          echo "agent-library-sync: run 'gh auth login' (or configure SSH keys), then retry."
          exit 0
        fi
      fi

      if [ -f "$REPO/sync.sh" ]; then
        exec bash "$REPO/sync.sh"
      fi
    '';
  };

  systemd.user.timers.agent-library-sync = {
    description = "Hourly agent-library sync";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnStartupSec = "2m";
      OnUnitActiveSec = "1h";
      Persistent = true;
    };
  };

  system.stateVersion = "26.11";
}
