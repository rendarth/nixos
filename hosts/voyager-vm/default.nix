# QEMU/KVM VM testing profile: voyager-vm
{ lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/vm.nix
  ];

  # Avoid 8GB VM OOM during llama_cpp / CUDA builds
  services.ollama.enable = lib.mkForce false;

  # No /etc/duo/skey in ephemeral test VMs
  voyager.duo.enable = false;
}
