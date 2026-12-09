# Notifications (mako): small boxes in the top-right corner. Started on demand
# over D-Bus; colours and font come from Stylix.
{
  stylix.targets.mako.enable = true;

  services.mako = {
    enable = true;
    settings = {
      anchor = "top-right";
      margin = 10;
      padding = 10;
      width = 320;
      border-size = 1;
      border-radius = 10;
      default-timeout = 5000;
      max-visible = 5;

      "urgency=critical".default-timeout = 0;
    };
  };
}
