{
  pkgs,
  inputs,
  userConfig,
  ...
}:

{
  documentation.enable = false;

  # home-manager reuses this pkgs (useGlobalPkgs), so these apply to both.
  nixpkgs = {
    hostPlatform = "aarch64-darwin";
    config.allowUnfree = true;
    overlays = import ../../overlays inputs;
  };

  imports = [
    ../../modules/darwin/apps.nix
    ../../modules/darwin/dock-apps.nix
    ../../modules/darwin/plists.nix
  ];

  programs.zsh.enable = true;

  environment = {
    shells = [ pkgs.zsh ];
    pathsToLink = [ "/share/zsh" ];
  };
  ids.gids.nixbld = 350;

  fonts.packages = import ../../modules/shared/fonts.nix { inherit pkgs; };

  # set up current user
  users.users.${userConfig.name} = {
    inherit (userConfig) name;
    home = "/Users/${userConfig.name}";
  };

  nix = {
    package = pkgs.nixVersions.latest;

    gc = {
      automatic = true;
      options = "--delete-older-than 60d";
    };

    # Hard-link identical files in the store (scheduled; the
    # auto-optimise-store setting is known to corrupt the store).
    optimise.automatic = true;

    settings = {
      experimental-features = "nix-command flakes";

      # Up to one build per CPU, each using at most 2 cores: at most about
      # 2x CPU count build threads, instead of 12 x 12 = 144 on an 8-CPU Mac.
      max-jobs = "auto";
      cores = 2;
      substituters = [
        "https://cache.nixos.org/"
        "https://nix-tools.cachix.org"
        "https://nix-community.cachix.org"
        "https://devenv.cachix.org"
        "https://claude-code.cachix.org"
      ];

      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-tools.cachix.org-1:ebBEBZLogLxcCvipq2MTvuHlP7ZRdkazFSQsbs0Px1A="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
        "claude-code.cachix.org-1:YeXf2aNu7UTX8Vwrze0za1WEDS+4DuI2kVeWEE4fsRk="
      ];
    };
  };

  # Matches darwinConfigurations."Hadyns-MacBook-Pro" in flake.nix, so
  # `darwin-rebuild switch --flake .` picks this config without `#name`.
  networking.hostName = "Hadyns-MacBook-Pro";

  # Touch ID for sudo (password still works). reattach makes it work inside
  # tmux and other detached sessions too.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  system = {
    primaryUser = userConfig.name;
    stateVersion = 4;
    defaults = {
      NSGlobalDomain = {
        AppleInterfaceStyle = "Dark";
        AppleShowAllExtensions = true;
        "com.apple.mouse.tapBehavior" = 1;
        "com.apple.trackpad.trackpadCornerClickBehavior" = 1;
        "com.apple.trackpad.enableSecondaryClick" = true;
        "com.apple.swipescrolldirection" = false;
      };

      loginwindow = {
        GuestEnabled = false;
      };

      trackpad = {
        Clicking = true;
        TrackpadRightClick = true;
      };

      finder = {
        CreateDesktop = false;
        FXEnableExtensionChangeWarning = false;
      };

      dock = {
        autohide = true;
        autohide-delay = 0.0;
        autohide-time-modifier = 1.0;
        orientation = "left";
        showhidden = true;
        show-recents = false;
        static-only = false;
        tilesize = 56;
      };
    };
  };
  targets.darwin.dock = {
    apps =
      let
        # Apps installed by home-manager (nixpkgs), not Homebrew.
        hmApp = name: {
          path = "/Users/${userConfig.name}/Applications/Home Manager Apps/${name}.app";
          tileType = "file";
        };
      in
      [
        "Slack"
        (hmApp "Ghostty")
        (hmApp "Emacs")
        (hmApp "Obsidian")
        "Vivaldi"
        "Firefox"
      ];

    others = [
      {
        path = "/Users/${userConfig.name}/Downloads";
        sort = "dateadded";
        view = "grid";
      }
    ];
  };

}
