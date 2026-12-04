# Graphical session: compositor and audio.
{ ... }:

{
  programs.sway = {
    enable = true;
    extraPackages = [ ];
  };

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
}
