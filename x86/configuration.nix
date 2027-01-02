# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, oncon
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  sops-nix,
  ...
}:
let
  inherit (lib.lists) head;
in
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub.device = "/dev/nvme0n1p1";

  hardware.graphics = {
    enable = true;
  };

  # Docker
  virtualisation.docker = {
    enable = true;
  };

  # loco-fxa
  services.loco-fxa = {
    enable = true;
    host = "http://100.96.166.98:5160";
    users = {
      "test@gmail.com" = {
        name = "test";
        password = "password";
      };
    };
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # TEMP
  nixpkgs.config.allowUnfree = true;
  services.pcscd.enable = true;
  security.polkit.enable = true;

  nixpkgs.config.permittedInsecurePackages = [
    "olm-3.2.16"
  ];

  # Greetd
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd sway";
        user = "greeter";
      };
    };
  };

  services.firefox-syncserver = {
    enable = true;
    database.type = "postgresql";
    secrets = builtins.toFile "sync-secrets" ''
      SYNC_MASTER_SECRET=this-secret-is-actually-leaked-to-/nix/store
    '';
    singleNode = {
      enable = true;
      hostname = "localhost";
      url = "http://localhost:5000";
    };
  };

  # Keyd
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        main = {
          capslock = "overload(nav, esc)";
        };
        nav = {
          h = "left";
          j = "down";
          k = "up";
          l = "right";
          u = "home";
          o = "end";
          i = "pageup";
          m = "pagedown";
        };
      };
    };
  };

  services.xremap = {
    enable = true;
    deviceName = "KabeDon NocFree_65U";
    serviceMode = "user";
    userName = "doge";
    withWlroots = true;
    debug = true;
    config = {
      keymap = [
        {
          name = "word deletion";
          application = {
            only = [ "librewolf" ];
          };
          remap = {
            "C-w" = "C-backspace";
          };
        }
      ];
    };
  };
  # Enable uinput support
  hardware.uinput.enable = true;

  # Allow input group to access the virtual input device
  services.udev.extraRules = ''
    KERNEL=="uinput", GROUP="input", TAG+="uaccess", MODE="0660"
  '';

  boot.kernelModules = [ "uinput" ];

  programs.pvpn = {
    enable = true;
    users = [ "doge" ];
  };

  services.tailscale = {
    enable = true;
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
    extraConfig = ''
      Match user git
        AllowTcpForwarding no
        AllowAgentForwarding no
        PasswordAuthentication no
        KbdInteractiveAuthentication no
        PermitTTY no
        X11Forwarding no
    '';
  };

  # Experimental features
  services.dbus.enable = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages;
  # boot.kernelPackages = pkgs.linuxKernel.packages.linux_7_1;

  networking.hostName = "giratina"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;
  networking.networkmanager.appendNameservers = [
    "8.8.8.8"
  ];

  # Set your time zone.
  time.timeZone = "America/Vancouver";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  environment.pathsToLink = [ "/libexec" ];

  # Sway
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  environment.systemPackages = with pkgs; [
    wl-clipboard
    grim
    slurp
    swaylock
    swayidle
    sway-audio-idle-inhibit
    vim
    wget
    acpi
    iw
    brightnessctl
    python3
    alsa-utils
    pulseaudio
    sysstat
    kitty
    libinput
  ];

  # services.xserver.displayManager.setupCommands = ''
  #   ${pkgs.xorg.xrandr}/bin/xrandr \
  #     --output DP-4 --primary \
  #     --output HDMI-0 --rotate left --right-of DP-4
  # '';

  # Configure keymap in X11
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  system.activationScripts.disableAutoMute = ''
    ${pkgs.alsa-utils}/bin/amixer -c 2 sset "Auto-Mute Mode" Disabled 
  '';

  # services.pulseaudio.enable = true;
  # OR
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.doge = {
    isNormalUser = true;
    extraGroups = [
      "input"
      "uinput"
      "wheel"
      "networkmanager"
      "pvpn"
      "docker"
    ]; # Enable ‘sudo’ for the user.
    shell = pkgs.zsh;
    home = "/home/doge";
    packages = with pkgs; [
      git
      tree
    ];
  };

  programs.firefox.enable = true;
  programs.zsh.enable = true;

  # Environment Variables
  environment.variables.EDITOR = "nvim";

  # Searxng
  services.searx = {
    enable = true;
    package = pkgsUnstable.searxng;
    # redisCreateLocally = true;
    settings = {
      outgoing = {
        enable_http2 = false;
        useragent_suffix = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36";
      };
      server = {
        bind_address = "0.0.0.0";
        port = "8081";
        secret_key = "thisisasupersecretkey";
        public_instance = false;
        limiter = false;
      };
    };
    limiterSettings.botdetection = {
      ip_limit = {
        filter_link_local = false;
        link_token = false;
      };
      ip_lists.pass_ip = [
        "100.109.48.104"
      ];
    };
    settings.search.formats = [
      "html"
      "json"
    ];
  };

  # services.hister = {
  #   enable = true;
  #   settings = {
  #     app = {
  #       search_url = "http://100.96.166.98:8081/search?q={query}";
  #     };
  #     server = {
  #       address = "[::]:4433";
  #       base_url = "http://100.96.166.98:4433";
  #     };
  #     # hotkeys.web = {
  #     # };
  #   };
  # };

  # Stylix
  stylix = {
    enable = true;
    polarity = "dark";
    image = ../shared/theme-files/wallpapers/snowflake.png;
    base16Scheme = ../shared/theme-files/base16/caelus.yaml;
  };

  # Direnv
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Backup systemd
  systemd.services.nixos-backup = {
    description = "Backup NixOS config to GitHub";
    script = ''
      			REPO_DIR="/home/doge/nixos-config/"
      			cd "$REPO_DIR"
      			git add -A
      			if ! git diff --cached --quiet; then
      					git commit -m "Auto backup: $(date '+%Y-%m-%d %H:%M:%S')"
      					git push origin master
      			fi
      		'';
    serviceConfig = {
      Type = "oneshot";
      User = "doge";
    };
    path = [
      pkgs.git
      pkgs.bash
      pkgs.openssh
    ];
  };

  systemd.timers.nixos-backup = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
    };
  };

  # # Immich
  services.immich = {
    enable = true;
    port = 2283;
    host = "0.0.0.0";
    openFirewall = true;
    mediaLocation = "/mnt/WD/collection/Photos/";
  };

  # NFS
  fileSystems."/mnt/WD" = {
    device = "100.120.67.80:/mnt/WD";
    fsType = "nfs";
    options = [
      "noauto"
      "x-systemd.automount"
      "_netdev"
      "nofail"
      "x-systemd.requires=tailscale-online.target"
      "x-systemd.after=tailscale-online.target"
    ];
  };

  # Sops
  sops = {
    defaultSopsFile = ../secrets/restic-password.yaml;
    age.keyFile = "/home/doge/age/secrets.txt";
    secrets = {
      restic-password = {
        sopsFile = ../secrets/restic-password.yaml;
      };

      restic-aws = {
        sopsFile = ../secrets/restic-aws.yaml;
      };

      cloudflared = {
        sopsFile = ../secrets/cloudflared.json;
        format = "json";
        key = "";
      };
    };
  };

  # Restic
  services.restic.backups = {
    photos = {
      paths = [ "/mnt/WD/collection/Photos/" ];
      repository = "s3:https://s3.amazonaws.com/photos-restic-s3";
      initialize = true;
      passwordFile = config.sops.secrets.restic-password.path;
      environmentFile = config.sops.secrets.restic-aws.path;

      pruneOpts = [
        "--keep-last 3"
      ];
      timerConfig = {
        OnCalendar = "weekly";
      };
    };
    git = {
      paths = [ "/var/lib/forgejo/" ];
      repository = "s3:https://s3.amazonaws.com/git-restic-s3";
      initialize = true;
      passwordFile = config.sops.secrets.restic-password.path;
      environmentFile = config.sops.secrets.restic-aws.path;

      pruneOpts = [
        "--keep-last 1"
      ];
      timerConfig = {
        OnCalendar = "daily";
      };
    };
  };

  services.nginx = {
    enable = true;
    virtualHosts."dogethebeast.xyz" = {
      root = "/var/www/webpage/";
      locations."/" = {
        tryFiles = "$uri $uri/ /index.html";
      };
    };
    virtualHosts."git.dogethebeast.xyz" = {
      locations."/" = {
        proxyPass = "http://localhost:3000";
      };
    };
    virtualHosts."matrix.dogethebeast.xyz" = {
      locations."/" = {
        proxyPass = "http://localhost:6167";
      };
    };
    virtualHosts."ntfy.dogethebeast.xyz" = {
      locations."/" = {
        proxyPass = "http://localhost:2586";
      };
    };
  };

  # Cloudflared
  services.cloudflared = {
    enable = true;
    tunnels = {
      "cbfd9bb9-b165-4e18-ab46-33f5b53f83b1" = {
        ingress = {
          "git.dogethebeast.xyz" = "http://localhost:80";
          "ssh.dogethebeast.xyz" = "ssh://localhost:22";
          "dogethebeast.xyz" = "http://localhost:80";
          "ntfy.dogethebeast.xyz" = "http://localhost:80";
          "matrix.dogethebeast.xyz" = "http://localhost:80";
          "photos.dogethebeast.xyz" = "http://localhost:2283";
          "music.dogethebeast.xyz" = "http://100.120.67.80:4533";
        };
        credentialsFile = "${config.sops.secrets.cloudflared.path}";

        default = "http_status:404";
      };
    };
  };

  # Forgejo
  services.forgejo = {
    enable = true;
    settings = {
      ui = {
        DEFAULT_THEME = "custom";
        THEMES = "forgejo-auto,forgejo-light,forgejo-dark,custom";
      };
      service.DISABLE_REGISTRATION = true;
      server = {
        DOMAIN = "git.dogethebeast.xyz";
        ROOT_URL = "https://git.dogethebeast.xyz/";
        SSH_DOMAIN = "git.dogethebeast.xyz";
        SSH_PORT = head config.services.openssh.ports;
        START_SSH_SERVER = false;
        SSH_USER = "forgejo";
      };
    };
  };

  systemd.tmpfiles.rules = [
    "d '${config.services.forgejo.customDir}/templates' - forgejo forgejo - -"
    "d '${config.services.forgejo.customDir}/public' - forgejo forgejo - -"
    "d '${config.services.forgejo.customDir}/public/assets' - forgejo forgejo - -"
    "d '${config.services.forgejo.customDir}/public/assets/css' - forgejo forgejo - -"
    "L+ '${config.services.forgejo.customDir}/public/assets/css/theme-custom.css' - forgejo forgejo - ${../shared/theme-files/forgejo/caelus.css}"
    "L+ '${config.services.forgejo.customDir}/templates/home.tmpl' - forgejo forgejo - ${../shared/theme-files/forgejo/home.tmpl}"
  ];

  services.matrix-tuwunel = {
    enable = true;

    settings.global = {
      server_name = "matrix.dogethebeast.xyz";

      address = [
        "0.0.0.0"
        "::1"
      ];
      port = [ 6167 ];

      allow_federation = true;
      allow_encryption = true;

      # Do not allow unrestricted public registration.
      allow_registration = true;
      registration_token = "helloawesomeworld";

      # Directory containing bridge registration files.
      # appservice_dir = "/etc/tuwunel/appservices";
    };
  };

  services.mautrix-whatsapp = {
    enable = true;
    settings = {
      homeserver = {
        address = "http://localhost:6167";
        domain = "matrix.dogethebeast.xyz";
      };
      bridge.permissions = {
        "@dogethebeast:matrix.dogethebeast.xyz" = "admin";
      };
    };
  };

  services.mautrix-discord = {
    enable = true;
    settings = {
      homeserver = {
        address = "http://localhost:6167";
        domain = "matrix.dogethebeast.xyz";
      };
      bridge.permissions = {
        "@dogethebeast:matrix.dogethebeast.xyz" = "admin";
      };
    };
  };
  services.mautrix-meta.instances.instagram = {
    enable = true;
    settings = {
      homeserver = {
        address = "http://localhost:6167";
        domain = "matrix.dogethebeast.xyz";
      };
      bridge.permissions = {
        "@dogethebeast:matrix.dogethebeast.xyz" = "admin";
      };
    };
  };

  services.ntfy-sh = {
    enable = true;
    settings = {
      behind-proxy = true;
      auth-default-access = "read-write";
      enable-signup = false;
      base-url = "https://ntfy.dogethebeast.xyz";
    };
  };
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [
    22
    8080
    11434
    49154
  ];
  networking.firewall.allowedUDPPorts = [ 49154 ];
  # Or disable the firewall altogether.
  networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "25.11"; # Did you read the comment?

}
