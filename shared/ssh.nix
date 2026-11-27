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
    };
  };
}
