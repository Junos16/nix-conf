# Base system for every NixOS host: desktop, laptop or server.
{ lib, pkgs, user, ... }:

{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;

  networking.networkmanager.enable = true;

  time.timeZone = lib.mkDefault "Asia/Kolkata";

  i18n.defaultLocale = lib.mkDefault "en_IN";
  i18n.extraLocaleSettings = lib.mkDefault {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # Set a password with `passwd` after the first boot.
  users.users.${user.name} = {
    isNormalUser = true;
    description = user.fullName;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    curl
    python3
    pciutils
  ];

  services.openssh.enable = true;
}
