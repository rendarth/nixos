{ config, lib, ... }:

let
  wms = config.my.desktop.wms;
in
{
  options.my.desktop.wms = lib.mkOption {
    type = lib.types.listOf (lib.types.enum [ "umbriel" "niri" "hyprland" "mango" "river" ]);
    default = [ "niri" ];
    description = "Wayland compositors to enable (selectable at SDDM).";
  };

  config = lib.mkMerge [
    (lib.mkIf (lib.elem "umbriel" wms) {
      programs.umbriel.enable = true;
    })

    (lib.mkIf (lib.elem "niri" wms) {
      programs.niri.enable = true;
    })

    (lib.mkIf (lib.elem "hyprland" wms) {
      programs.hyprland = {
        enable = true;
        withUWSM = true;
      };
    })

    (lib.mkIf (lib.elem "mango" wms) {
      programs.mango.enable = true;
    })

    (lib.mkIf (lib.elem "river" wms) {
      programs.river-classic.enable = true;
    })
  ];
}
