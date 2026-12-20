# VM guest support (QEMU/KVM + SPICE) for testing before bare-metal install.
{ ... }:

{
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;
  hardware.graphics.enable = true;

  # Allow wlroots/MangoWM to run on QXL/software-rendered virtual GPUs
  environment.sessionVariables = {
    WLR_RENDERER_ALLOW_SOFTWARE = "1";
    WLR_NO_HARDWARE_CURSORS = "1";
  };
}
