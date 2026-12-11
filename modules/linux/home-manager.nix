# Linux home-manager configuration. Settings shared with darwin live in
# ../shared/profile.nix; this file holds only what is linux-specific.
# Works standalone (any Linux distro with nix + home-manager) or within NixOS.
{
  pkgs,
  lib,
  userConfig,
  ...
}:

{
  # pkgs (overlays + allowUnfree) is built in flake.nix; overlays are in ../../overlays.
  imports = [
    ../shared
    ../shared/secureEnv/onePassword.nix
    ../shared/work.nix
  ];

  home = {
    homeDirectory = "/home/${userConfig.name}";

    packages = pkgs.callPackage ./packages.nix { } ++ [
      pkgs.ghostty
      pkgs.wofi
    ];
  };

  gtk = {
    enable = true;
    # Catppuccin Mocha (dark) — matches the forced-dark GNOME color-scheme
    # below and the Catppuccin Mocha terminal/editor palette used elsewhere.
    theme = {
      name = "catppuccin-mocha-blue-standard";
      package = pkgs.catppuccin-gtk.override {
        accents = [ "blue" ];
        size = "standard";
        variant = "mocha";
      };
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.catppuccin-papirus-folders.override {
        flavor = "mocha";
        accent = "blue";
      };
    };
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  settings.ghostty.fontSize = 12;

  wayland.windowManager.sway = {
    enable = true;
    config = {
      modifier = "Mod4";
      terminal = "ghostty";
      menu = "wofi --show drun";

      input."*".xkb_layout = "us";

      startup = [ { command = "ghostty"; } ];

      keybindings =
        let
          mod = "Mod4";
        in
        lib.mkOptionDefault (
          {
            "${mod}+q" = "kill";
            "${mod}+f" = "fullscreen toggle";
            "${mod}+v" = "floating toggle";
          }
          // builtins.listToAttrs (
            builtins.genList (i: {
              name = "${mod}+${toString (i + 1)}";
              value = "workspace number ${toString (i + 1)}";
            }) 9
          )
          // builtins.listToAttrs (
            builtins.genList (i: {
              name = "${mod}+Shift+${toString (i + 1)}";
              value = "move container to workspace number ${toString (i + 1)}";
            }) 9
          )
        );

      gaps = {
        inner = 5;
        outer = 10;
      };

      bars = [ ];
    };

  };
}
