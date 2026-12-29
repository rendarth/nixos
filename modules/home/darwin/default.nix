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

    # Mail & Calendar links -> Brave (register Gmail / Google Calendar as protocol handlers in Brave)
    BRAVE_APP=""
    for candidate in "/Applications/Nix Apps"/Brave*.app /Applications/Brave*.app; do
      if [ -d "$candidate" ]; then
        BRAVE_APP="$candidate"
        break
      fi
    done
    if [ -n "$BRAVE_APP" ]; then
      BRAVE_ID=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$BRAVE_APP/Contents/Info.plist" 2>/dev/null || true)
      if [ -n "$BRAVE_ID" ]; then
        $DUTI -s "$BRAVE_ID" mailto 2>/dev/null || true
        $DUTI -s "$BRAVE_ID" webcal 2>/dev/null || true
        # Force-install Bitwarden & SponsorBlock (parity with spear-of-hope)
        /usr/bin/defaults write "$BRAVE_ID" ExtensionInstallForcelist -array \
          "nngceckbapebfimnlniiiahkandclblb;https://clients2.google.com/service/update2/crx" \
          "mnjggcdmjocbbbhaepdhchncahnbgone;https://clients2.google.com/service/update2/crx" 2>/dev/null || true
      fi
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
