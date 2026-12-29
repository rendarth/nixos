{ ... }:

{
  system.defaults = {
    # Dock: effectively disabled on hover (1000s delay)
    dock = {
      autohide = true;
      autohide-delay = 1000.0;
      autohide-time-modifier = 0.0;
      show-recents = false;
      mru-spaces = false;
      minimize-to-application = true;
      persistent-apps = [ ];
      persistent-others = [ ];
    };

    # Spaces: separate spaces per display (recommended for AeroSpace)
    spaces.spans-displays = false;

    # Global macOS UX & hidden native menu bar (SketchyBar replaces it)
    NSGlobalDomain = {
      _HIHideMenuBar = true;
      AppleShowAllExtensions = true;
      ApplePressAndHoldEnabled = false;
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
      "com.apple.swipescrolldirection" = true;
    };

    # Trackpad: tap-to-click & right-click
    trackpad = {
      Clicking = true;
      TrackpadRightClick = true;
    };

    # Finder: developer-friendly defaults
    finder = {
      AppleShowAllExtensions = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      FXPreferredViewStyle = "Nlsv";
    };
  };

  # Apply menu bar / Dock defaults and ensure fish is the login shell
  system.activationScripts.postActivation.text = ''
    /usr/bin/killall SystemUIServer ControlCenter Dock 2>/dev/null || true
    if [ "$(/usr/bin/dscl . -read /Users/pat UserShell | /usr/bin/awk '{print $2}')" != "/run/current-system/sw/bin/fish" ]; then
      /usr/bin/chsh -s /run/current-system/sw/bin/fish pat
    fi
  '';
}
