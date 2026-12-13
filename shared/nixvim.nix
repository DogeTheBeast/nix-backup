{
  lib,
  config,
  pkgs,
  ...
}:
let
  citruszest = pkgs.vimUtils.buildVimPlugin {
    name = "citruszest";
    src = pkgs.fetchFromGitHub {
      owner = "zootedb0t";
      repo = "citruszest.nvim";
      rev = "e6fed9ec3d0ac190b1387379c138ba5e23a1f4f9";
      hash = "sha256-3MEAVKAblGysBhlrCf8j7Pf79tmylkjTnQkg6cvKMjg=";
    };
  };
  neominimap = pkgs.vimUtils.buildVimPlugin {
    name = "neominimap";
    src = pkgs.fetchFromGitHub {
      owner = "Isrothy";
      repo = "neominimap.nvim";
      rev = "0676085d898019f06044923934e38663f5efa290";
      hash = "sha256-EcV/mdleyopQsJ/t/Whl6Yf/2ORb9rnhHuc2Ue1E1Bw=";
    };
  };
  gutentags = pkgs.vimUtils.buildVimPlugin {
    name = "gutentags";
    src = pkgs.fetchFromGitHub {
      owner = "ludovicchabant";
      repo = "vim-gutentags";
      rev = "aa47c5e29c37c52176c44e61c780032dfacef3dd";
      hash = "sha256-Y+CFG55h0APxuFwHgUE+o3LJNprBWFyuuZCPrKNgzb4=";
    };
  };
  pi = pkgs.vimUtils.buildVimPlugin {
    name = "pi";
    src = pkgs.fetchFromGitHub {
      owner = "pablopunk";
      repo = "pi.nvim";
      rev = "9b619b4f9fb96fa4dc1a6a7776a651980cd819a0";
      hash = "sha256-xtA3Ylu6kB5QF3KJ+4eDDO1PJhcTZVZyS3ei96Hs4bM=";
    };
  };
  vim-be-better = pkgs.vimUtils.buildVimPlugin {
    name = "vim-be-better";
    src = pkgs.fetchFromGitHub {
      owner = "szymonwilczek";
      repo = "vim-be-better";
      rev = "60e0214598d9d0bac8253e8b53a72eace4af92d3";
      hash = "sha256-bbIhh5A1135UVMdQxUVMEHlqf1tCSbDP8QYQGg/OMa0=";
    };
  };
  pi-nvim = pkgs.vimUtils.buildVimPlugin {
    name = "pi.nvim";
    src = pkgs.fetchFromGitHub {
      owner = "kurochenko";
      repo = "pi.nvim";
      rev = "b13e47d1d49d08c67c075556f46cb0d73625260f";
      hash = "sha256-yiCLuKF+ATLHzDWkAbotWuAxIk4AbC61Yam8NUOhqOA=";
    };
  };
in
{
  programs.nixvim = {
    enable = true;
    opts = {
      cursorline = true;
      relativenumber = true;
      number = true;
      expandtab = false;
      tabstop = 2;
      softtabstop = 2;
      shiftwidth = 2;
      clipboard = "unnamedplus";
      ignorecase = true;
      smartcase = true;
      wrap = false;
      sidescrolloff = 36;
      undofile = true;
    };
    diagnostic.settings = {
      virtual_text = false;
      virtual_lines = true;
      underline = true;
      severity_sort = true;
    };

    globals = {
      gutentags_ctags_extra_args = [
        "--exclude=target"
        "--exclude=.direnv"
      ];
      mapleader = ",";
    };

    extraPackages = with pkgs; [
      prettierd
      rustfmt
      nixfmt
    ];

    plugins = {
      telescope = {
        enable = true;
        keymaps = {
          "ff" = {
            action = "find_files";
          };
          "fg" = {
            action = "live_grep";
          };
          "fp" = {
            action = "grep_string";
          };
          "fe" = {
            action = "treesitter";
          };
          "fr" = {
            action = "lsp_references";
          };
          "fq" = {
            action = "builtin";
          };
        };
      };

      lualine = {
        enable = true;
        settings = {
          options.theme = "codedark";
          sections = {
            lualine_a = [ "mode" ];
            lualine_b = [
              "branch"
              "diff"
              "diagnostics"
            ];
            lualine_c = [
              {
                __unkeyed-1 = "filename";
                path = 1;
              }
            ];
            lualine_x = [
              {
                __unkeyed-1 = "encoding";
                __unkeyed-2 = "filetype";
              }
            ];
            lualine_y = [ "progress" ];
            lualine_z = [ "location" ];
          };
        };
      };

      comment = {
        enable = true;
      };

      conform-nvim = {
        enable = true;
        settings = {
          format_on_save = {
            lspFallback = true;
            timeout = 500;
          };
          formatters_by_ft = {
            html = [ "prettierd" ];
            css = [ "prettierd" ];
            javascript = {
              __unkeyed-1 = "prettierd";
              stop_after_first = true;
            };
            javascriptreact = [ "prettierd" ];
            json = [ "prettierd" ];
            rust = [ "rustfmt" ];
            nix = [ "nixfmt" ];
            tex = [ "latexindent" ];
          };
          formatters = {
            latexindent = {
              command = "latexindent";
              args = [
                "-l"
                "latexindent.yaml"
                "-w"
                "$FILENAME"
              ];
              stdin = false;
            };
          };
          log_level = "trace";
        };
      };

      blink-cmp = {
        enable = true;
        settings = {
          appearance = {
            nerd_font_variant = "mono";
          };
          keymap.preset = "super-tab";
        };
      };

      lsp = {
        enable = true;
        servers = {
          rust_analyzer = {
            enable = true;
            installCargo = true;
            installRustc = true;
          };
          ts_ls = {
            enable = true;
          };
          texlab = {
            enable = true;
          };
          pylsp = {
            enable = true;
          };
          dartls = {
            enable = true;
          };
        };
      };

      treesitter = {
        enable = true;
        # highlight.enable = true;
      };

      gitsigns = {
        enable = true;
      };

      vimtex = {
        enable = true;
        texlivePackage = pkgs.texliveFull;
        settings = {
          compiler_method = "latexmk";
          view_method = "zathura";
          compiler_latexmk = {
            build_dir = "build";
            callback = 1;
            continuous = 1;
            executable = "latexmk";
            options = [
              "-pdf"
              "-auxdir=build"
              "-synctex=1"
              "-interaction=nonstopmode"
              "-file-line-error"
            ];
          };
        };
      };
      web-devicons.enable = true;
    };

    extraPlugins = [
      citruszest
      neominimap
      gutentags
      vim-be-better
      pi-nvim
    ];

    extraConfigLua = ''
      				vim.cmd.colorscheme("citruszest")

      				init = function()

      				vim.g.neominimap = {
      					auto_enable = true,
      				}
      				end

            vim.api.nvim_create_user_command("We", function()
              vim.cmd("noautocmd write")
            end, {})
      vim.g.vim_be_better_default_difficulty = "easy"
    '';
  };
}
