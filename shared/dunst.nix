{
  lib,
  config,
  pkgs,
  ...
}:

let
  colors = config.lib.stylix.colors;
  c = name: "#${colors.${name}}";
in
{
  services.dunst = {
    enable = true;
    settings = {
      global = {
        width = "350";
        height = "300";
        offset = "50";
        origin = "top-right";
        transparency = 10;
        frame_color = c "base09";
        background = c "base02";
        max_icon_size = 128;
      };
      # urgency_normal = lib.mkForce {
      #   background = "#050C10FF";
      # };
    };
  };
}
