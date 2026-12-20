# PipeWire audio stack (replaces pipewire/pulse/wireplumber user units).
{ pkgs, ... }:

{
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # Use the `pw-jack <cmd>` wrapper when JACK compatibility is needed.
    wireplumber.enable = true;
  };
# adding pavu just in case
    environment.systemPackages = with pkgs; [
    pavucontrol
  ];
}
