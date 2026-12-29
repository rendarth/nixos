{ ... }:

{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      # Declaratively remove unmanaged Homebrew formulae and casks
      cleanup = "zap";
    };

    taps = [
      "nikitabobko/tap"
      "FelixKratz/formulae"
    ];

    brews = [
      "borders"
      "sketchybar"
    ];

    casks = [
      # Window management
      "aerospace"

      # Lean laptop GUI app set (parity with spear-of-hope)
      "brave-browser"
      "libreoffice"
      "mullvad-vpn"
      "notunes"
      "obsidian"
      "orbstack"
      "raycast"
      "spotify"
      "vesktop"
      "vscodium"
    ];
  };
}
