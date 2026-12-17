# Program configuration shared by every home config (darwin + linux).
{ pkgs, config, ... }:
{
  programs = {
    bat = {
      enable = true;
      extraPackages = with pkgs.bat-extras; [
        batdiff
        batman
        batgrep
        batwatch
      ];
      # Kanagawa has no built-in bat theme, so the tmTheme files are vendored.
      # The attribute name is the theme name; delta and magit-delta use it too.
      themes = {
        "Kanagawa Wave".src = ./tools/themes/kanagawa-wave.tmTheme;
        "Kanagawa Lotus".src = ./tools/themes/kanagawa-lotus.tmTheme;
      };
      # auto:system follows the macOS appearance, even when bat's output is
      # piped (such as the fzf preview). Elsewhere it uses the dark theme.
      config = {
        theme = "auto:system";
        theme-dark = "Kanagawa Wave";
        theme-light = "Kanagawa Lotus";
      };
    };

    btop = {
      enable = true;
      settings = {
        theme_background = false;
        # btop ships kanagawa-wave and kanagawa-lotus. It cannot follow the
        # system appearance, so it uses the dark Wave variant.
        color_theme = "kanagawa-wave";
      };
    };

    # Emacs is provided by the dotemacs module below (nixpkgs emacs + emacs-plus
    # system-appearance patch on Darwin), so the built-in programs.emacs is off.
    emacs.enable = false;

    dotemacs = {
      enable = true;
      # Live, writable checkout: ~/.emacs.d out-of-store symlink so straight.el
      # can write to ~/.emacs.d/straight and config.org edits need no rebuild.
      configPath = "${config.home.homeDirectory}/src/dotemacs.d";
      # Cross-platform Emacs from the dotemacs flake: patched on Darwin plus every
      # config package on load-path (Nix-managed, not straight.el). Provided by the
      # dotemacs overlay added in each platform's nixpkgs.overlays.
      package = pkgs.emacs-dotemacs;
    };

    jq.enable = true;

    lazydocker.enable = true;

    mcfly = {
      enable = true;
      fzf.enable = true;
    };

    ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "*" = {
          ForwardAgent = false;
          ServerAliveInterval = 0;
          ServerAliveCountMax = 3;
          Compression = false;
          AddKeysToAgent = "no";
          HashKnownHosts = false;
          UserKnownHostsFile = "~/.ssh/known_hosts";
          ControlMaster = "no";
          ControlPath = "~/.ssh/master-%r@%n:%p";
          ControlPersist = "no";
        };
      };
    };

    eza = {
      enable = true;
      git = true;
      icons = "auto";
      extraOptions = [
        "--group-directories-first"
        "--header"
        "--long"
      ];
    };

    direnv = {
      enable = true;
      enableZshIntegration = false;
      nix-direnv.enable = true;
      config.global.log_filter = "^(loading|using nix|error|deny|allow).*$";
    };

    fzf = {
      enable = true;
      # mcfly owns Ctrl-R (sourced after fzf); cede fzf's history widget to it.
      # Per-shell form avoids the fzf >=0.66.0 guard on the global option.
      historyWidget.zsh.command = "";
      # Kanagawa Wave. fzf takes one fixed palette, so it uses the dark variant.
      colors = {
        fg = "#DCD7BA,bg:#1F1F28,hl:#FF5D62";
        "fg+" = "#DCD7BA,bg+:#2D4F67,hl+:#FF5D62";
        border = "#54546D,header:#FF5D62,gutter:#1F1F28,label:#DCD7BA";
        spinner = "#E6C384,info:#957FB8";
        pointer = "#E6C384,marker:#7E9CD8,prompt:#957FB8";
      };
      defaultOptions = [
        "--style minimal"
      ];
    };

    gh-dash.enable = true;

    opencode.enable = true;

    ripgrep.enable = true;

    # Note-taking. fzf is already enabled above, so zk's interactive mode
    # (`zk edit -i` / `zk list -i`) shells out to fzf automatically; the
    # settings below give it a bat-powered preview and open notes in nvim.
    zk = {
      enable = true;
      settings = {
        note = {
          language = "en";
          default-title = "Untitled";
          # Slug the title so new notes read like `guitar-lessons.md` and are
          # safe against `:` `/` `?` in titles. Random IDs are still used as a
          # fallback via id-* below when a note has no title.
          filename = "{{slug title}}";
          extension = "md";
          id-charset = "alphanum";
          id-length = 4;
          id-case = "lower";
          # Keep zk's index clean: these dirs hold non-notes (templates,
          # deleted notes, attachments). Globs are relative to the notebook root.
          exclude = [
            "templates"
            ".trash"
            "assets"
          ];
        };
        # `[[wiki-links]]` instead of Markdown links, and `#hashtag` indexing.
        # Kept here (not in the notebook's .zk/config.toml) so the whole zk
        # config is declarative and survives re-init of the notebook.
        format.markdown = {
          link-format = "wiki";
          hashtags = true;
        };
        tool = {
          editor = "nvim";
          pager = "less -FIRX";
          fzf-preview = "bat -p --color always {-1}";
        };
        # Treat links to non-existent notes as errors in LSP-aware editors.
        lsp.diagnostics.dead-link = "error";
      };
    };

    yazi = {
      enable = true;
      extraPackages = with pkgs; [
        rich-cli
      ];
      shellWrapperName = "y";
      initLua = ''
        require('git'):setup()
        require('starship'):setup()
      '';
      plugins = {
        "git" = pkgs.yaziPlugins.git;
        "rich-preview" = pkgs.yaziPlugins.rich-preview;
        "starship" = pkgs.yaziPlugins.starship;
      };
      settings = {
        plugin = {
          prepend_previewers = [
            {
              url = "*.csv";
              run = "rich-preview";
            }
            {
              url = "*.md";
              run = "rich-preview";
            }
            {
              url = "*.rst";
              run = "rich-preview";
            }
            {
              url = "*.ipynb";
              run = "rich-preview";
            }
            {
              url = "*.json";
              run = "rich-preview";
            }
          ];
        };
      };
    };

    starship = {
      enable = true;
      enableZshIntegration = false;
      settings = builtins.fromTOML (
        builtins.readFile "${pkgs.starship}/share/starship/presets/pure-preset.toml"
      );
    };

    zsh = {
      enable = true;
      enableCompletion = true;
      autocd = true;
      autosuggestion.enable = true;
      initContent = ''
        # Source local secrets if they exist
        [[ -f ~/.zshenv.local ]] && source ~/.zshenv.local

        autoload -U promptinit; promptinit
        prompt pure

        # direnv hook — skip activation in Node projects
        _direnv_hook() {
          if [[ ! -f "$PWD/package.json" ]]; then
            eval "$(direnv export zsh)"
          fi
        }
        typeset -ag precmd_functions
        if (( ! ''${precmd_functions[(I)_direnv_hook]} )); then
          precmd_functions=(_direnv_hook $precmd_functions)
        fi

        eval "$(fnm env --use-on-cd --shell zsh)"
      '';

      plugins = [
        {
          name = "fzf-tab";
          src = "${pkgs.zsh-fzf-tab}/share/fzf-tab";
        }
        {
          name = pkgs.zsh-nix-shell.pname;
          inherit (pkgs.zsh-nix-shell) src;
        }
        {
          name = pkgs.pure-prompt.pname;
          inherit (pkgs.pure-prompt) src;
        }
      ];
      syntaxHighlighting.enable = true;
    };

    z-lua = {
      enable = true;
      enableZshIntegration = true;
      options = [
        "enhanced"
        "once"
        "fzf"
      ];
    };
  };
}
