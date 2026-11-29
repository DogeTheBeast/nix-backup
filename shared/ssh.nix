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
      "palkia" = {
        HostName = "100.120.67.80";
        User = "raspberrypi";
      };
      "giratina" = {
        HostName = "100.96.166.98";
        User = "doge";
      };
    };
  };
}
