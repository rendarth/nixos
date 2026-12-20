# Bare-metal host profile: voyager (ASUS ROG NUC14SRK)
{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/graphics.nix
  ];

  # Cisco Duo PAM for passwordless sudo (requires /etc/duo/skey on host)
  voyager.duo.enable = true;
}
