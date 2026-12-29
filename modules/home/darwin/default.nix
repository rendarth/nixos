{ lib, pkgs, ... }:

{
  imports = [
    ../common
    ./aerospace.nix
    ./sketchybar.nix
  ];

  home.homeDirectory = "/Users/pat";

  # Declarative default app associations via duti
  home.activation.setDefaultApps = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    DUTI="${pkgs.duti}/bin/duti"

    # Mail & Calendar links + debloat policies -> Brave Browser
    BRAVE_ID="com.brave.Browser"
    if [ -d "/Applications/Brave Browser.app" ]; then
      $DUTI -s "$BRAVE_ID" mailto 2>/dev/null || true
      $DUTI -s "$BRAVE_ID" webcal 2>/dev/null || true

      # Debloat Brave (disable Rewards, Wallet, VPN, Leo AI, News, Talk, Tor, telemetry)
      /usr/bin/defaults write "$BRAVE_ID" BraveRewardsDisabled -bool true
      /usr/bin/defaults write "$BRAVE_ID" BraveWalletDisabled -bool true
      /usr/bin/defaults write "$BRAVE_ID" BraveVPNDisabled -bool true
      /usr/bin/defaults write "$BRAVE_ID" BraveAIChatEnabled -bool false
      /usr/bin/defaults write "$BRAVE_ID" BraveNewsDisabled -bool true
      /usr/bin/defaults write "$BRAVE_ID" BraveTalkDisabled -bool true
      /usr/bin/defaults write "$BRAVE_ID" TorDisabled -bool true
      /usr/bin/defaults write "$BRAVE_ID" MetricsReportingEnabled -bool false

      # Force-install Bitwarden & SponsorBlock (parity with spear-of-hope)
      /usr/bin/defaults write "$BRAVE_ID" ExtensionInstallForcelist -array \
        "nngceckbapebfimnlniiiahkandclblb;https://clients2.google.com/service/update2/crx" \
        "mnjggcdmjocbbbhaepdhchncahnbgone;https://clients2.google.com/service/update2/crx"
    fi

    # Word docs, spreadsheets, presentations & PDFs -> LibreOffice
    if [ -d "/Applications/LibreOffice.app" ]; then
      for ext in doc docx odt rtf xls xlsx ods csv ppt pptx odp pdf; do
        $DUTI -s org.libreoffice.script ".$ext" all 2>/dev/null || true
      done
      $DUTI -s org.libreoffice.script com.adobe.pdf all 2>/dev/null || true
    fi

    # Text, markdown, config & code files -> VSCodium
    if [ -d "/Applications/VSCodium.app" ]; then
      for uti in public.plain-text public.source-code public.shell-script public.json public.yaml public.xml; do
        $DUTI -s com.vscodium "$uti" all 2>/dev/null || true
      done
      for ext in txt md markdown json yaml yml toml ini conf cfg env log nix sh fish py js ts jsx tsx html css rs go c h cpp java sql xml; do
        $DUTI -s com.vscodium ".$ext" all 2>/dev/null || true
      done
    fi
  '';
}
