# macOS home-manager configuration. Settings shared with linux live in
# ../shared/profile.nix; this file holds only what is darwin-specific.
{
  pkgs,
  userConfig,
  ...
}:

{
  # pkgs comes from the darwin system (useGlobalPkgs); overlays are in ../../overlays.
  imports = [
    ../shared
    ./colima.nix
  ];

  home = {
    homeDirectory = "/Users/${userConfig.name}";

    packages = pkgs.callPackage ./packages.nix { };

    sessionPath = [ "/opt/homebrew/bin" ];

    keyboard = {
      enableKeyMapping = true;
      remapCapsLockToControl = true;
    };
  };

  settings = {
    ghostty = {
      adjustCellHeight = "35%";
      fontSize = 14;
    };
    wallpaper = {
      enable = true;
      file = ../shared/config/wallpaper/kanagawa.jpg;
    };
    colima = {
      enable = true;

      config = {
        cpu = 4;
        memory = 8;
      };
    };
  };
}
