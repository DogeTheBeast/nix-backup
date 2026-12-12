{
  config,
  lib,
  pkgs,
  ...
}:

let
  colors = config.lib.stylix.colors;
  c = name: "#${colors.${name}}";
  papirusIcons = "${pkgs.papirus-icon-theme}/share/icons/Papirus/48x48/status";
  volumeIcon = level: "${papirusIcons}/notification-audio-volume-${level}.svg";
  brightnessIcon = level: "${papirusIcons}/notification-display-brightness-${level}.svg";
  keyboardIcon = "${papirusIcons}/notification-keyboard-brightness.svg";
  notifyLevel = pkgs.writeShellApplication {
    name = "notify-level";
    runtimeInputs = [ pkgs.libnotify ];
    text = ''
      type="''${1:-volume}"
      value="''${2:-0}"
      state="''${3:-}"

      case "$type" in
        volume)
          title="Volume"
          if [ "$state" = "muted" ]; then
            icon="${volumeIcon "muted"}"
          elif [ "$value" -lt 34 ]; then
            icon="${volumeIcon "low"}"
          elif [ "$value" -lt 67 ]; then
            icon="${volumeIcon "medium"}"
          else
            icon="${volumeIcon "high"}"
          fi
          ;;
        brightness)
          title="Brightness"
          if [ "$value" -le 0 ]; then
            icon="${brightnessIcon "off"}"
          elif [ "$value" -lt 34 ]; then
            icon="${brightnessIcon "low"}"
          elif [ "$value" -lt 67 ]; then
            icon="${brightnessIcon "medium"}"
          elif [ "$value" -lt 100 ]; then
            icon="${brightnessIcon "high"}"
          else
            icon="${brightnessIcon "full"}"
          fi
          ;;
        keyboard)
          title="Keyboard backlight"
          icon="${keyboardIcon}"
          ;;
        *)
          echo "unknown notification type: $type" >&2
          exit 2
          ;;
      esac

      if [ "$state" = "muted" ]; then
        body="Muted ($value%)"
      else
        body="$value%"
      fi

      exec dunstify \
        --appname="system" \
        --expire-time=1500 \
        --stack-tag="$type" \
        --icon="$icon" \
        --hint="int:value:$value" \
        "$title" "$body"
    '';
  };

  # All volume handling lives here: keyboard shells out to one command,
  # no multi-line pipelines inside the sway config.
  volumeControl = pkgs.writeShellApplication {
    name = "volume-control";
    runtimeInputs = [
      pkgs.pulseaudio
      pkgs.gnugrep
      pkgs.procps
    ];
    text = ''
      step="''${2:-5}"

      case "''${1:-}" in
        up)
          pactl set-sink-mute @DEFAULT_SINK@ 0
          pactl set-sink-volume @DEFAULT_SINK@ "+''${step}%"
          ;;
        down)
          pactl set-sink-mute @DEFAULT_SINK@ 0
          pactl set-sink-volume @DEFAULT_SINK@ "-''${step}%"
          ;;
        mute)
          pactl set-sink-mute @DEFAULT_SINK@ toggle
          ;;
        *)
          echo "usage: volume-control {up|down|mute} [step]" >&2
          exit 2
          ;;
      esac

      volume=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -o -m1 '[0-9]\+%' | tail -1 | tr -d '%')

      if pactl get-sink-mute @DEFAULT_SINK@ | grep -q yes; then
        ${notifyLevel}/bin/notify-level volume "$volume" muted
      else
        ${notifyLevel}/bin/notify-level volume "$volume"
      fi

      # refresh the i3blocks volume block (signal 11 in shared/i3blocks.nix)
      pkill -RTMIN+11 i3blocks 2>/dev/null || true
    '';
  };

  # Backlight control: `backlight-control <display|keyboard> <up|down> [step]`
  backlightControl = pkgs.writeShellApplication {
    name = "backlight-control";
    runtimeInputs = with pkgs; [
      brightnessctl
      coreutils
      gnused
      procps
    ];
    text = ''
      target="''${1:-}"
      direction="''${2:-}"
      step="''${3:-5}"

      case "$target" in
        display)
          device_args=()
          notify_type=brightness
          signal=10
          ;;
        keyboard)
          device_args=(--device=kbd_backlight)
          notify_type=keyboard
          signal=12
          ;;
        *)
          echo "usage: $0 <display|keyboard> <up|down> [step]" >&2
          exit 2
          ;;
      esac

      case "$direction" in
        up) delta="+''${step}%" ;;
        down) delta="''${step}%-" ;;
        *)
          echo "usage: $0 <display|keyboard> <up|down> [step]" >&2
          exit 2
          ;;
      esac

      brightnessctl "''${device_args[@]}" set "$delta"

      percent=$(brightnessctl -m "''${device_args[@]}" info | cut -d, -f4 | tr -d '%')
      ${notifyLevel}/bin/notify-level "$notify_type" "$percent"

      # refresh the i3blocks backlight blocks (10 = display, 12 = keyboard)
      pkill -RTMIN+"$signal" i3blocks 2>/dev/null || true
    '';
  };
in
{
  wayland.windowManager.sway = {
    enable = true;
    systemd.enable = true;
    config = lib.mkMerge [
      (rec {
        modifier = "Mod4";
        fonts = {
          names = [ "JetBrains Mono NL" ];
        };
        colors.focused = lib.mkForce {
          border = c "base09";
          background = c "base01";
          text = c "base05";
          indicator = c "base09";
          childBorder = c "base09";
        };

        keybindings = {
          "${modifier}+Return" = "exec kitty";
          "${modifier}+q" = "kill";
          "${modifier}+space" = "exec rofi -show drun";
          "${modifier}+h" = "focus left";
          "${modifier}+j" = "focus down";
          "${modifier}+k" = "focus up";
          "${modifier}+l" = "focus right";
          "${modifier}+Shift+h" = "move left";
          "${modifier}+Shift+j" = "move down";
          "${modifier}+Shift+k" = "move up";
          "${modifier}+Shift+l" = "move right";
          "${modifier}+semicolon" = "split h";
          "${modifier}+v" = "split v";
          "${modifier}+f" = "fullscreen toggle";
          "${modifier}+Shift+space" = "floating toggle";
          "${modifier}+1" = "workspace number 1";
          "${modifier}+2" = "workspace number 2";
          "${modifier}+3" = "workspace number 3";
          "${modifier}+4" = "workspace number 4";
          "${modifier}+5" = "workspace number 5";
          "${modifier}+6" = "workspace number 6";
          "${modifier}+7" = "workspace number 7";
          "${modifier}+8" = "workspace number 8";
          "${modifier}+9" = "workspace number 9";
          "${modifier}+b" = "workspace Browser";
          "${modifier}+e" = "workspace Editor";
          "${modifier}+d" = "workspace Ranger";
          "${modifier}+s" = "workspace Music";
          "${modifier}+m" = "workspace Mail";
          "${modifier}+Shift+1" = "move container to workspace number 1";
          "${modifier}+Shift+2" = "move container to workspace number 2";
          "${modifier}+Shift+3" = "move container to workspace number 3";
          "${modifier}+Shift+4" = "move container to workspace number 4";
          "${modifier}+Shift+5" = "move container to workspace number 5";
          "${modifier}+Shift+6" = "move container to workspace number 6";
          "${modifier}+Shift+7" = "move container to workspace number 7";
          "${modifier}+Shift+8" = "move container to workspace number 8";
          "${modifier}+Shift+9" = "move container to workspace number 9";
          "${modifier}+Shift+b" = "move container to workspace Browser";
          "${modifier}+Shift+e" = "move container to workspace Editor";
          "${modifier}+Shift+d" = "move container to workspace Ranger";
          "${modifier}+Shift+s" = "move container to workspace Music";
          "${modifier}+Shift+m" = "move container to workspace Mail";
          "${modifier}+Shift+r" = "exec swaymsg reload";
          "${modifier}+r" = "mode resize";
          "XF86AudioMute" = "exec ${volumeControl}/bin/volume-control mute";
          "XF86AudioLowerVolume" = "exec ${volumeControl}/bin/volume-control down";
          "XF86AudioRaiseVolume" = "exec ${volumeControl}/bin/volume-control up";
          "XF86AudioPlay" = "exec playerctl play-pause";
          "XF86AudioNext" = "exec playerctl next";
          "XF86AudioPrev" = "exec playerctl previous";
        };
        modes = {
          resize = {
            h = "resize shrink width 10 px or 10 ppt";
            j = "resize grow height 10 px or 10 ppt";
            k = "resize shrink height 10 px or 10 ppt";
            l = "resize grow width 10 px or 10 ppt";
            Return = "mode default";
            Escape = "mode default";
          };
        };
        window.border = 4;
        window.titlebar = false;
        terminal = "kitty";
      })

      # X86
      (lib.mkIf (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
        output."*".scale = "0.8";

        output.DP-2 = {
          transform = "270";
          position = "2400,0";
        };
        output.DP-1 = {
          position = "0,0";
        };

        keybindings = {
          "Mod4+grave" =
            ''exec sh -c 'grim -g \"$(slurp)\" - | tee ~/Pictures/screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png | wl-copy' '';
          "Mod4+bracketright" = "move workspace to output right";
          "Mod4+bracketleft" = "move workspace to output left";
        };

        bars = [
          {
            statusCommand = "i3blocks -c ${config.xdg.configHome}/i3blocks/bottom";
            position = "bottom";
            extraConfig = ''
              workspace_min_width 36
            '';
            colors = {
              focusedWorkspace = {
                border = c "base08";
                background = c "base00";
                text = c "base07";
              };
            };
          }
        ];
      })

      # ARM
      (lib.mkIf (pkgs.stdenv.hostPlatform.system == "aarch64-linux") {
        output."*".scale = "1.3";
        keybindings =
          let
            bl =
              target: direction: step:
              "exec ${backlightControl}/bin/backlight-control ${target} ${direction} ${toString step}";
            brightness = bl "display";
            keyboard = bl "keyboard";
          in
          lib.mkAfter {
            "Mod4+less" =
              ''exec sh -c 'grim -g \"$(slurp)\" - | tee ~/Pictures/screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png | wl-copy' '';
            "XF86MonBrightnessUp" = brightness "up" 5;
            "XF86MonBrightnessDown" = brightness "down" 5;
            "Shift+XF86MonBrightnessUp" = brightness "up" 1;
            "Shift+XF86MonBrightnessDown" = brightness "down" 1;
            "XF86LaunchA" = keyboard "down" 5;
            "XF86Search" = keyboard "up" 5;
          };
        bars = [
          {
            statusCommand = "i3blocks -c ${config.xdg.configHome}/i3blocks/top";
            position = "top";
            extraConfig = ''
              workspace_min_width 36
            '';
            colors = {
              focusedWorkspace = {
                border = c "base08";
                background = c "base00";
                text = c "base07";
              };
            };
          }
        ];
      })
    ];
  };

  programs.swaylock = {
    enable = true;
    settings = lib.mkForce {
      # Background
      color = c "base00";

      # Indicator
      indicator-radius = 100;
      indicator-thickness = 14;

      # Normal
      ring-color = c "base08";
      inside-color = c "base01";
      line-color = c "base02";
      text-color = c "base05";

      # Cleared
      ring-clear-color = c "base0C";
      inside-clear-color = c "base01";
      line-clear-color = c "base02";
      text-clear-color = c "base05";

      # Caps Lock
      ring-caps-lock-color = c "base0A";
      inside-caps-lock-color = c "base01";
      line-caps-lock-color = c "base02";
      text-caps-lock-color = c "base05";

      # Verifying
      ring-ver-color = c "base0B";
      inside-ver-color = c "base01";
      line-ver-color = c "base02";
      text-ver-color = c "base05";

      # Wrong password
      ring-wrong-color = c "base08";
      inside-wrong-color = c "base01";
      line-wrong-color = c "base02";
      text-wrong-color = c "base05";

      # Feedback
      show-failed-attempts = true;
    };
  };

  services.swayidle =
    let
      lock = "${pkgs.swaylock}/bin/swaylock --daemonize";
      display = status: "${pkgs.sway}/bin/swaymsg 'output * power ${status}'";
    in
    {
      enable = true;
      timeouts = [
        {
          timeout = 300;
          command = "${pkgs.dunst}/bin/dunstify 'Locking in 30 seconds'";
        }
        {
          timeout = 345;
          command = lock;
        }
        # {
        #   timeout = 400;
        #   command = "${pkgs.systemd}/bin/systemctl sleep";
        # }
      ];
      events = {
        before-sleep = lock;
        unlock = display "on";
      };
    };
}
