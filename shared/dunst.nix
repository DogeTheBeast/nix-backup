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
        width = "400";
        height = "300";
        offset = "(80,80)";
        origin = "top-right";
        gap_size = "8";
        frame_color = c "base09";
        background = c "base01";
        max_icon_size = 128;
        font = "JetBrains Mono NL 10";
        format = "<b>%s</b>\n\n%b\n%p";
        mouse_left_click = "close_current";
        mouse_right_click = "do_action";
        mouse_middle_click = "close_all";
        sort = "update";
      };
    };
  };
}
