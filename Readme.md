# Nix Configuration

A flake-based declarative system configuration using [nix-darwin](https://github.com/LnL7/nix-darwin) and [home-manager](https://github.com/nix-community/home-manager) for macOS and Linux. Only requires nix to be installed — home-manager is bootstrapped from the flake.

This configuration provides a complete development environment with:
- Cross-platform support (macOS via nix-darwin, any Linux via standalone home-manager)
- Modular structure for shared, darwin-specific, and linux-specific configurations
- Work profile support with separate configurations and certificates
- Custom modules for Git, AWS, Docker, .NET, 1Password integration, and more
- Comprehensive development tools including Neovim (via nix-nvim), Emacs (via the dotemacs flake), and Ghostty terminal

## Repository Structure

```
.
├── flake.nix                 # Main entry point, inputs & user config
├── install.sh                # Bootstrap script (nix, nix-darwin, homebrew, rosetta)
├── devenv.nix                # Dev shell via devenv (nodejs) + git-hooks
├── .github/
│   └── workflows/            # CI: fmt/statix/deadnix checks + weekly flake update
├── hosts/
│   └── darwin/               # macOS system configuration
│       ├── default.nix       # Base darwin config (nix settings, system defaults, dock)
│       └── work/             # Work machine build target
│           ├── certificates.nix # Work certificates
│           └── default.nix   # Work-specific config (ep flake registry)
├── modules/
│   ├── shared/               # Cross-platform modules
│   │   ├── default.nix       # Shared module entrypoint
│   │   ├── profile.nix       # Settings common to darwin + linux homes
│   │   ├── home-manager.nix  # Program configurations (programs.*)
│   │   ├── packages.nix      # Shared packages
│   │   ├── fonts.nix         # Font packages
│   │   ├── work.nix          # Work-specific settings
│   │   ├── ghostty/          # Terminal configuration
│   │   ├── config/           # Static config files & assets
│   │   │   └── wallpaper/    # Wallpaper images
│   │   ├── settings/
│   │   │   └── wallpaper.nix # Desktop wallpaper
│   │   ├── secureEnv/
│   │   │   └── onePassword.nix # 1Password integration
│   │   └── tools/
│   │       ├── aws.nix       # AWS CLI & profiles
│   │       ├── docker.nix    # docker-login ECR helper
│   │       ├── dotnet.nix    # .NET SDKs & NuGet
│   │       ├── git.nix       # Git configuration
│   │       └── koji.nix      # Conventional commit tool
│   ├── darwin/               # macOS-specific modules
│   │   ├── apps.nix          # Homebrew packages (incl. Raycast)
│   │   ├── colima.nix        # Docker virtualisation (launchd agent)
│   │   ├── home-manager.nix  # Darwin home-manager config
│   │   ├── packages.nix      # Darwin-specific packages
│   │   ├── dock-apps.nix     # Dock configuration
│   │   ├── plists.nix        # Plist modifications
│   │   └── work/             # Work-specific darwin modules
│   │       ├── aws.nix       # Work AWS configuration
│   │       └── default.nix   # Work darwin entrypoint
│   └── linux/                # Linux-specific modules
│       ├── home-manager.nix  # Linux home-manager config (Sway, GTK)
│       └── packages.nix      # Linux-specific packages
└── overlays/
    └── default.nix           # The one overlay list (darwin system + linux)
```

## Installation

### Prerequisites

1. Install [Nix](https://nixos.org/download.html):
   ```bash
   sh <(curl -L https://nixos.org/nix/install) --daemon
   ```

2. (macOS) Install [Homebrew](https://brew.sh/):
   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

### Setup

> On a fresh macOS machine, `install.sh` bootstraps the whole flow (sudo check,
> Homebrew, Nix, repo clone, nix-darwin, Rosetta). The manual steps below are
> the equivalent if you'd rather run them yourself.

1. Create and clone the configuration:
   ```bash
   sudo mkdir -p /etc/nix-darwin
   sudo chown $(id -nu):$(id -ng) /etc/nix-darwin
   git clone <your-repo> /etc/nix-darwin
   ```

2. Update `flake.nix` with your user details:
   ```nix
   userConfig = {
     name = "your-username";
     fullName = "Your Name";
     email = "your@email.com";
     githubUser = "your-github";

     # Optional: Git workspace-specific settings
     gitWorkspaces = {
       "src/work" = {
         user = {
           email = "work@company.com";
           name = userConfig.fullName;
         };
         core = {
           autocrlf = "input";
         };
       };
     };
   };
   ```

3. Apply the configuration:
   ```bash
   # macOS
   nix run nix-darwin/master#darwin-rebuild -- switch --flake /etc/nix-darwin

   # Linux (any distro — only nix required)
   nix run home-manager/master -- switch --flake /etc/nix-darwin#your-username
   ```

## Updating

```bash
# Update flake inputs
nix flake update

# Rebuild (macOS)
darwin-rebuild switch --flake /etc/nix-darwin

# Rebuild (Linux)
home-manager switch --flake /etc/nix-darwin#your-username
```

## Continuous Integration

GitHub Actions workflows live in `.github/workflows/`:

- **`check.yml`** — runs on every push and pull request. Checks formatting
  (`nix fmt -- --ci`), lints with `statix`, and fails on dead code via
  `deadnix`.
- **`update.yml`** — scheduled weekly (Monday 9am NZST) and manually
  dispatchable. Runs `nix flake update` and opens a `chore: update flake inputs`
  pull request from the `flake-update` branch.

## Modules

### Koji (`tools.koji`)

Configures Koji, a conventional commit message tool with emoji support and interactive prompts.

```nix
tools.koji = {
  enable = true;
  emoji = true;                # Prepend commits with emoji
  autocomplete = true;         # Scope autocomplete from history
  breakingChanges = true;      # Prompt for breaking changes
  issues = true;               # Prompt for issue references
  sign = false;                # GPG sign commits

  # Customise commit types
  commitTypes = [
    { name = "feat"; emoji = "✨"; description = "A new feature"; }
    { name = "fix"; emoji = "🐛"; description = "A bug fix"; }
    # ... more types
  ];
};
```

### Git (`tools.git`)

Configures Git with aliases, delta diff viewer, lazygit, tig, git-crypt, and workspace-specific settings.

```nix
tools.git = {
  enable = true;
  userName = "Your Name";
  userEmail = "your@email.com";
  githubUser = "username";

  # Per-directory git config overrides
  workspaces = {
    "src/work" = {
      user = {
        email = "work@company.com";
        name = "Your Name";
      };
      core = {
        autocrlf = "input";
      };
    };
  };
};
```

### AWS (`tools.aws`)

Manages AWS CLI profiles with support for SSO sessions, static credentials, and external credential processes.

```nix
tools.aws = {
  enable = true;

  # SSO session with multiple profiles
  sessions = {
    my-sso = {
      sso_startUrl = "https://company.awsapps.com/start";
      sso_region = "ap-southeast-2";
      profiles = {
        dev = {
          sso_account_id = "123456789012";
          sso_role_name = "Developer";
          region = "ap-southeast-2";
        };
        prod = {
          sso_account_id = "210987654321";
          sso_role_name = "ReadOnly";
          region = "ap-southeast-2";
        };
      };
    };
  };

  # Standalone SSO profiles
  ssoProfiles = {
    legacy = {
      sso_start_url = "https://old.awsapps.com/start";
      sso_account_id = "111111111111";
      sso_role_name = "Admin";
      sso_region = "us-east-1";
      region = "us-east-1";
    };
  };

  # External credential process
  externalCredentials = {
    special = "/path/to/credential/file";
  };
};
```

### .NET (`tools.dotnet`)

Installs .NET SDKs (8.0, 9.0, 10.0) and configures private NuGet sources with environment variable support.

```nix
tools.dotnet = {
  enable = true;
  nugetSources = {
    private-feed = {
      url = "https://nuget.pkg.github.com/org/index.json";
      userName = "username";
      password = "%ENV_VAR_WITH_TOKEN%";  # Use with secureEnv
    };
  };
};
```

The module also installs `csharprepl` (an interactive C# REPL) and `lazydotnet` (a TUI for driving .NET projects), and sets `DOTNET_ROOT` plus `~/.dotnet/tools` on the path.

### 1Password (`secureEnv.onePassword`)

Syncs secrets from 1Password to the system keychain, exposing them as environment variables or SSH keys.

```nix
secureEnv.onePassword = {
  enable = true;
  namespace = "nixConfig";  # Keychain account name

  sessionVariables = {
    API_TOKEN = {
      vault = "Development";
      item = "API Keys";
      field = "token";
    };
  };

  sshKeys = {
    deploy_key = {
      vault = "DevOps";
      item = "Deploy SSH Key";
      field = "private key";
    };
  };
};
```

Secrets are stored in macOS Keychain (or libsecret on Linux) and cached in `~/.zshenv.local` during activation. This allows secrets to be retrieved at shell startup without repeated 1Password authentication prompts or slow keychain lookups.

### Docker (`tools.docker`)

Installs a `docker-login` helper script that verifies AWS SSO authentication
(offering `aws sso login` if needed) and logs Docker into the EP ECR registry.
It needs the `ecr` AWS profile from `modules/darwin/work/aws.nix` and is
enabled on the work Mac. The `docker` CLI itself comes from Colima.

```nix
tools.docker = {
  enable = true;
};
```

### Colima (`settings.colima`, macOS only)

Docker virtualisation for macOS using Colima with Apple Virtualisation framework,
run as a launchd agent.

```nix
settings.colima = {
  enable = true;
  config = {
    cpu = 4;
    memory = 8;
    autoActivate = true;
    forwardAgent = true;
    network = {
      address = true;
      dns = [ "8.8.8.8" ];
      dnsHosts = {
        "local.dev" = "127.0.0.1";
      };
    };
  };
};
```

### Dock (`targets.darwin.dock`)

Declaratively configure macOS Dock applications.

```nix
targets.darwin.dock = {
  apps = [
    "Slack"     # a bare name means /Applications/<name>.app (Homebrew casks)
    "Firefox"
    {
      # apps from nixpkgs live under ~/Applications/Home Manager Apps
      path = "/Users/you/Applications/Home Manager Apps/Ghostty.app";
      tileType = "file";
    }
  ];

  others = [
    {
      path = "/Users/you/Downloads";
      sort = "dateadded";
      view = "grid";
      display = "folder";
    }
  ];
};
```

### Wallpaper (`settings.wallpaper`)

Set desktop wallpaper declaratively.

```nix
settings.wallpaper = {
  enable = true;
  file = ./path/to/wallpaper.jpg;
};
```

### Plists (`targets.darwin.plists`)

Modify macOS plist files via PlistBuddy.

```nix
targets.darwin.plists = {
  "Library/Preferences/com.example.app.plist" = {
    "Setting:Key" = "value";
  };
};
```

## Homebrew Integration

Homebrew packages are managed via `modules/darwin/apps.nix`:

```nix
  homebrew = {
    enable = true;
    casks = [
      "1password"
      "brave-browser"
      "firefox"
      "vivaldi"
      "postman"
      "slack"
      "rider"
      "spotify"
      "raycast"
    ];

    global.brewfile = true;
    onActivation = {
      cleanup = "zap";      # Remove unlisted packages
      autoUpdate = true;
      upgrade = true;
      extraFlags = [ "--force" ];
    };
  };
```

## Included Programs

The configuration includes numerous CLI tools and programs:

- **Shells**: zsh (with the pure prompt, fzf-tab, syntax highlighting, autosuggestions), mcfly history search
- **Editors**: Neovim (nix-nvim), Emacs (via the dotemacs flake — `emacs-dotemacs`, with a live `~/src/dotemacs.d` checkout)
- **Terminals**: Ghostty (Catppuccin Latte/Mocha theme, Maple Mono NF font; SSH terminfo/env shell integration)
- **Dev Tools**: direnv, devenv, lazygit, tig, lazydocker, gh (GitHub CLI), gh-dash, github-mcp-server, opencode, claude-code, gemini-cli, koji, scooter, cmake, gcc (Linux only), shfmt, shellcheck, stylelint, dockfmt, nixd, nixfmt
- **File Management**: yazi (with git, starship + rich-preview plugins for CSV/MD/RST/JSON/IPYNB), eza, fd, ripgrep, bat (with extras), duf, gdu, moreutils
- **Languages**: .NET 8/9/10 (with csharprepl and lazydotnet), Bun, fnm (Node version manager)
- **LSPs**: typescript-language-server, tailwindcss-language-server, lua-language-server, nil (Nix), csharp-language-server (Roslyn wrapper for C#), marksman (Markdown), prettierd, vscode-langservers-extracted (ESLint)
- **Containers**: Docker (with docker-credential-helpers), Colima
- **Virtualisation**: UTM (macOS)
- **Infrastructure**: Terraform, SpiceDB (spicedb + spicedb-zed CLI)
- **Kafka**: redpanda-client, kafkactl, kcat
- **Utilities**: btop, jq, z-lua (directory jumping), posting (API client), tabiew (CSV viewer), kew (music player), mitmproxy, rich-cli
- **Databases**: DBeaver (`dbeaver-bin`)
- **Browsers**: Brave, Firefox, Vivaldi, Helium (via NUR)

## Key Bindings

- **Caps Lock** is remapped to **Control** (macOS)

## Flake Inputs

- **nixpkgs**: NixOS/nixpkgs nixos-unstable
- **nix-darwin**: LnL7/nix-darwin for macOS configuration
- **home-manager**: nix-community/home-manager for user environment
- **emacs-overlay**: nix-community/emacs-overlay for latest Emacs builds
- **dotemacs**: hadyny/.emacs.d — the Emacs configuration flake (provides the `emacs-dotemacs` package and home-manager module)
- **nix-nvim**: hadyny/nix-nvim for custom Neovim configuration
- **nur**: nix-community/NUR for additional packages
- **claude-code**: sadjow/claude-code-nix for Claude Code CLI

## Platform-Specific Features

### macOS (Darwin)
- Homebrew integration with automatic cleanup
- Touch ID for `sudo` (also inside tmux)
- Dock configuration
- Raycast launcher setup
- Plist modification support
- Work profile with certificates
- Colima Docker virtualisation

### Linux
- Sway window manager with themed configuration (Super modifier, ghostty terminal)
- Wayland display server with wofi application launcher
- GTK theming (Catppuccin Mocha, Papirus-Dark icons)
- Emacs daemon service (`emacs-dotemacs`)
- 1Password GUI and Brave
- Works on any Linux distribution — only requires nix and home-manager
