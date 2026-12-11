{
  lib,
  config,
  pkgs,
  ...
}:

{
  programs.matui = {
    enable = true;
    respect_notification_close_reason = true;
    theme = {
      timestamp = "#a39d8c";
      meta = "#656a60";
      divider = "cyan";
      day_label = "gray";
      error = "red";
      warning = "yellow";
      accent = "green";
      mention = "magenta";
      gutter = "magenta";
      media = "blue";
      border = "gray";
      border_focused = "lightgreen";
    };
  };
}
