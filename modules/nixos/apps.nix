{ pkgs, inputs, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};

  # Chrome Web Store extension IDs to force-install in Brave.
  braveExtensions = [
    "nngceckbapebfimnlniiiahkandclblb" # Bitwarden
    "mnjggcdmjocbbbhaepdhchncahnbgone" # SponsorBlock
  ];
in
{
  imports = [
    inputs.nix-flatpak.nixosModules.nix-flatpak
    inputs.spicetify-nix.nixosModules.default
  ];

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
      # Custom remote example:
      # {
      #   name = "remote-name";
      #   location = "https://example.com/repo/app.flatpakrepo";
      # }
    ];
    packages = [
      # Flathub package example:
      # "com.example.App"
      # Custom-origin package example:
      # {
      #   appId = "com.example.App";
      #   origin = "remote-name";
      # }

      # Not on Flathub (install manually via .flatpak bundle from mailcraft.dev / GitHub releases)
      # "io.github.billsecond.mailcraft"
      # "org.jeffvli.feishin"
      # "org.gtk.Gtk3theme.adw-gtk3-dark"
      # "org.gtk.Gtk3theme.Breeze"
    ];
  };

  # ---------------------------------------------------------------------------
  # Apps & Managed Policies
  # ---------------------------------------------------------------------------
  # spicetify-nix installs Spotify automatically (do not also add pkgs.spotify)
  programs.spicetify = {
    enable = true;
    enabledExtensions = with spicePkgs.extensions; [
      hidePodcasts
      # adblock
      # shuffle
    ];
    theme = spicePkgs.themes.sleek;
    # colorScheme = "UltraBlack"; # or "custom" with customColorScheme for matugen/Home Manager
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
  environment.systemPackages = with pkgs; [
    # Core apps
    brave-origin
    vesktop
    libreoffice
    filezilla
    qbittorrent
    obsidian

    # Dev & CLI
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

    # AI
    antigravity-cli
    opencode
    voxtype
    herdr
  ];

  # ---------------------------------------------------------------------------
  # placeholder comment section
  # ---------------------------------------------------------------------------
}
