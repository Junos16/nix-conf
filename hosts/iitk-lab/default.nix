# IITK lab desktop (Intel, no discrete GPU).
{ user, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos
    ../../modules/nixos/desktop.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Keep user services (iitk-net keepalive) running without a login.
  users.users.${user.name}.linger = true;

  # First NixOS release installed on this machine. Do not change.
  system.stateVersion = "26.05";
}
