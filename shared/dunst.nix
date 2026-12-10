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
  # Papirus provides the status icons used by the OSD notifications
  # (see shared/sway.nix notify-level).
  home.packages = [ pkgs.papirus-icon-theme ];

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
        # Only hicolor/locolor are installed system-wide, so dunst's default
        # (Adwaita) resolves nothing. Papirus has audio-volume-*,
        # display-brightness-* and keyboard-brightness-*.
        icon_theme = "Papirus";
        icon_position = "left";
        max_icon_size = 128;
        font = "JetBrains Mono NL 10";
        format = "<b>%s</b>\n\n%b\n%p";
        mouse_left_click = "close_current";
        mouse_right_click = "do_action";
        mouse_middle_click = "close_all";
        sort = "update";
        progress_bar_height = "8";
        progress_bar_frame_width = "0";
        highlight = c "base0D";
      };
    };
  };
}
