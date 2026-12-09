# Base system for every NixOS host: desktop, laptop or server.
{ lib, pkgs, user, ... }:

{
  imports = [ ./theme.nix ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;

  networking.networkmanager.enable = true;

  # Keyboard for every session: the console (and tty login), niri (which reads
  # it from systemd-localed) and X11 apps. Hosts may change the layout.
  services.xserver.xkb = {
    layout = lib.mkDefault "us";
    options = "caps:escape";
  };
  console.useXkbConfig = true;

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
    shell = pkgs.zsh;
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

  # Login shell; the per-user config comes from home-manager.
  programs.zsh.enable = true;
  environment.pathsToLink = [ "/share/zsh" ]; # completions for user packages

  services.openssh.enable = true;
}
