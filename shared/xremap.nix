{ lib, config, ... }:
{
  services.xremap = {
    enable = true;
    # userName = "doge";
    withWlroots = true;
    deviceName = "KabeDon NocFree_65U";
    serviceMode = "system";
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
}
