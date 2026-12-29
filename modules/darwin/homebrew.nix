{ ... }:

{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      # Keep "none" initially so existing apps on voyager are not unexpectedly removed.
      cleanup = "none";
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
      "alacritty"
      "brave-browser"
      "obsidian"
      "orbstack"
      "raycast"
      "spotify"
      "vesktop"
      "vscodium"
    ];
  };
}
