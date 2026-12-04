{
  pkgs,
  pkgsUnstable,
  inputs,
  config,
  ...
}:
{

  # programs.pi-coding-agent = {
  #   enable = true;
  #   package = pkgsUnstable.pi-coding-agent;
  #   context = "You are already in the working directory. You don't need to CD to any other external directory";
  #   settings = {
  #     packages = [
  #       "npm:pi-simplify"
  #       "npm:pi-plan"
  #       "npm:pi-permission-system"
  #       "npm:pi-subagents"
  #     ];
  #
  #     defaultProvider = "opencode-go";
  #     defaultModel = "deepseek-v4-flash";
  #
  #     # subagents = {
  #     # };
  #   };
  # };
  home.packages = [
    pkgsUnstable.pi-coding-agent
  ];

  home.file.".pi/agent/settings.json".text = builtins.toJSON {
    packages = [
      "npm:pi-plan"
      "npm:@gotgenes/pi-permission-system"
      "npm:pi-subagents"
      "npm:@demigodmode/pi-web-agent"
      "npm:pi-compass"
      "https://github.com/ayghri/i-have-adhd"
      "npm:@upstash/context7-pi"
      "npm:pi-mcp-adapter"
      "npm:@raidou/pi-notify"
      "https://github.com/DogeTheBeast/pi-Jev-browser.git"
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
      osc9 = false;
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
      };

      external_directory = "ask";
    };
  };
  # 	{
  #   "piNotify": {
  #     "enabled": true, // master on/off switch (default: true)
  #     "notifyTools": [], // tools that trigger "Tool call" notifications (default: empty, i.e. no tool notifications)
  #     "notifySymbol": "🔔", // symbol appended to tmux window title (empty string to disable)
  #     "desktop": true, // send native desktop notifications via node-notifier / Windows toast (default: true)
  #     "osc777": true, // emit terminal OSC 777 notifications, title + body (default: true)
  #     "osc9": true, // emit terminal OSC 9 notifications, body only (default: true)
  #     "dashboardTmuxKey": "alt+d", // tmux jump key offered by default for the dashboard window (triggered directly; enable dashboardTmuxKeyNeedsPrefix for prefix + key)
  #     "dashboardTmuxKeyNeedsPrefix": false, // require the tmux prefix before the dashboard key (default: false, i.e. no prefix needed)
  #     "finished": true, // enable/disable "Idle" notification
  #     "events": {
  #       "my:custom:event": "Custom event triggered", // custom event channel -> notification message
  #       "other:event": false, // set to false to disable a specific event
  #     },
  #     "finishedThrottleSecs": 0, // 0 = always notify; >0 = skip finished toasts for runs shorter than N seconds
  #     "onlyNotifyWhenUnfocused": true, // only notify when user has been inactive
  #     "unfocusedActivityThresholdSecs": 30, // seconds of inactivity before considering user "unfocused"
  #   },
  # }

  # MCP
  # home.file.".pi/agent/mcp.json".text = builtins.toJSON {
  # };

  # home.file.".pi/agent/pi-jev-browser.config.json".text = builtins.toJSON {
  #   typesafe = {
  #     baseUrl = "https://openrouter.ai/api/alpha/decisions";
  #   };
  # };
}
