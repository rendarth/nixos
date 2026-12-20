# VM guest support (QEMU/KVM + SPICE) for testing before bare-metal install.
{ ... }:

{
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;
  hardware.graphics.enable = true;
}
