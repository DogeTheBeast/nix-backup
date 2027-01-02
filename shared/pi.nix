{
  pkgs,
  pkgsUnstable,
  inputs,
  config,
  ...
}:
{

  home.packages = [
    pkgsUnstable.pi-coding-agent
  ];

  home.file.".pi/agent/settings.json".text = builtins.toJSON {
    packages = [
      "npm:@gotgenes/pi-permission-system"
      "npm:pi-subagents"
      "npm:pi-mcp-adapter"
      "npm:@specode/pi-subscription-usage"
      "npm:@raidou/pi-notify"
      "npm:pi-file-diff"
      "npm:pi-diff-widget"
    ];

    defaultProvider = "opencode-go";
    defaultModel = "deepseek-v4.1-flash";
    subagents = {
      defaultModel = "deepseek-v4.1-flash";
      defaultProvider = "opencode-go";
    };

    # Notification
    piNotify = {
      enabled = true;
      desktop = true;
      osc9 = true;
      osc777 = false;
      finished = true;
    };
  };

  home.file.".pi/agent/AGENTS.md".text = ''
    	 # Working directory discipline                                                                                                                                                                                                       
                                                                                                                                                                                                                                            
       Every bash command already runs in the project root — the harness passes the                                                                                                                                                         
       working directory itself. Never start a bash command with `cd`.                                                                                                                                                                      
                                                                                                                                                                                                                                            
       Wrong:  cd /home/doge/packages/phaze && ./gradlew assembleDebug                                                                                                                                                                      
       Right:  ./gradlew assembleDebug                                                                                                                                                                                                      
                                                                                                                                                                                                                                            
       If you start writing `cd ... &&`, delete it before sending: the shell is                                                                                                                                                             
       already in the correct directory, so the prefix is redundant noise.
  '';

  # Permissions
  home.file.".pi/agent/extensions/pi-permission-system/config.json".text = builtins.toJSON {
    permission = {
      "*" = "allow";

      path = {
        "*" = "allow";
        "*.env" = "deny";
        "*.env.*" = "deny";
        "*.env.example" = "allow";
      };

      bash = {
        "*" = "ask";
        "cat *" = "allow";
        "sed *" = "allow";
        "head *" = "allow";
        "tail *" = "allow";
        "grep *" = "allow";
        "find *" = "allow";
        "ls *" = "allow";
        "echo *" = "allow";
        "sort *" = "allow";
        "wc *" = "allow";
        "rm -rf *" = "deny";
        "sudo *" = "ask";
        "rg *" = "allow";
      };

      external_directory = "ask";
    };
  };
}
