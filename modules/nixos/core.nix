{ pkgs, ... }:

{
  # ---------------------------------------------------------------------------
  # Nix & Flakes
  # ---------------------------------------------------------------------------
  # Allow proprietary/unfree packages
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };

  environment.systemPackages = [ pkgs.git ];

  # ---------------------------------------------------------------------------
  # auto updates
  # ---------------------------------------------------------------------------
  system.autoUpgrade = {
  	enable = true;
  	dates = "monthly";
  	flake = "/etc/nixos#spear-of-hope";
  	flags = [
  		"--recreate-lock-file";
  		"--commit-lock-file";
  	];
  };

  # ---------------------------------------------------------------------------
  # automatic cleanup
  # ---------------------------------------------------------------------------
  nix.gc.automatic = true;
  nix.gc.dates = "daily";
  nix.gc.options = "--delete-older-than-10d";

  # ---------------------------------------------------------------------------
  # Networking & Time
  # ---------------------------------------------------------------------------
  time.timeZone = "America/Phoenix";

  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  services.resolved.enable = true;

  # Allow non-root FUSE mounts to use --allow-other
  programs.fuse.userAllowOther = true;

  # ---------------------------------------------------------------------------
  # Fonts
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

  # ---------------------------------------------------------------------------
  # placeholder comment section
  # ---------------------------------------------------------------------------
}
  # ---------------------------------------------------------------------------
  # Placeholder comment section
  # ---------------------------------------------------------------------------
