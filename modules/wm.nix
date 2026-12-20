# Window Manager (MangoWM) and Desktop Shell (DMS).
# Isolated from desktop.nix so swapping WM or shell later is a single-file change.
{ ... }:

{
  programs.mango.enable = true;
  programs.dux-shell.enable = true;
}
