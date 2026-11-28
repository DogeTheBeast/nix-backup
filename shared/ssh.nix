{
  lib,
  config,
  pkgs,
  ...
}:

{
  programs.ssh = {
    enable = true;
    settings = {
      "git.dogethebeast.xyz" = {
        HostName = "ssh.dogethebeast.xyz";
        User = "forgejo";
        ProxyCommand = "${pkgs.cloudflared}/bin/cloudflared access ssh --hostname %h";
      };
      "raspberrypi" = {
        HostName = "100.120.67.80";
        User = "raspberrypi";
      };
    };
  };
}
