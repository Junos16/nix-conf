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

  # Indian English (dates, units, currency) for every category. LANG spells
  # out the charset so every library sees UTF-8 (xkbcommon would otherwise
  # assume Latin-1 and find no compose table for dead keys). glibc names that
  # locale plain "en_IN", so the locale archive is built from its real name.
  i18n.defaultLocale = "en_IN.UTF-8";
  i18n.glibcLocales = pkgs.glibcLocales.override {
    allLocales = false;
    locales = [
      "C.UTF-8/UTF-8"
      "en_US.UTF-8/UTF-8"
      "en_IN/UTF-8"
    ];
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
