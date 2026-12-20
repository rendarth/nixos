# Window Manager (MangoWM) and Desktop Shell (DMS).
# Isolated from desktop.nix so swapping WM or shell later is a single-file change.
{ pkgs, inputs, ... }:

let
  kwepaperpicker = inputs.kwepaperpicker.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  programs.mango.enable = true;
  programs.dux-shell.enable = true;

  environment.systemPackages = [
    kwepaperpicker
  ];
}
