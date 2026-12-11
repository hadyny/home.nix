# Composition module for all shared home-manager modules
#
# Import this single file to get all shared functionality:
#   imports = [ ../shared ];
#
# nixpkgs overlays and allowUnfree are not set here: they belong to whoever
# builds pkgs (the darwin system, or flake.nix for linux). See overlays/.
#
{ inputs, ... }:
{
  imports = [
    # Shared configuration (not options)
    ./profile.nix
    ./home-manager.nix

    # Editors
    inputs.dotemacs.homeModules.default

    # Terminal
    ./ghostty

    # Settings
    ./settings/wallpaper.nix

    # Tools
    ./tools/aws.nix
    ./tools/docker.nix
    ./tools/dotnet.nix
    ./tools/git.nix
    ./tools/koji.nix
    ./tools/obsidian
    ./tools/tuxedo.nix
  ];
}
