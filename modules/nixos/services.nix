{ pkgs, inputs, ... }:

{
  # ---------------------------------------------------------------------------
  # System Services & Security
  # ---------------------------------------------------------------------------
  services.fstrim.enable = true;
  hardware.bluetooth.enable = true;
  services.power-profiles-daemon.enable = true;
  systemd.oomd.enable = true;

  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };

  # Cisco Duo PAM for passwordless sudo (disabled — unconfigured placeholders)
  # security.duosec = {
  #   pam.enable = true;
  #   integrationKey = "YOUR_IKEY";
  #   secretKeyFile = "/etc/duo/skey";
  #   host = "api-XXXXXXXX.duosecurity.com";
  #   autopush = true;
  #   failmode = "safe";
  # };
  #
  # security.pam.services.sudo.rules.auth.duo = {
  #   enable = true;
  #   control = "sufficient";
  #   modulePath = "${pkgs.duo-unix}/lib/security/pam_duo.so";
  #   order = 11000;
  # };

  # Ollama (disabled for now)
  # services.ollama = {
  #   enable = true;
  #   package = pkgs.ollama-cuda;
  # };

  # ---------------------------------------------------------------------------
  # placeholder comment section
  # ---------------------------------------------------------------------------
}
