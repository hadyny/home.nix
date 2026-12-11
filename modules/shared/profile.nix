# User profile shared by every home config (darwin + linux): the settings both
# platforms want. Platform files (modules/{darwin,linux}/home-manager.nix) add
# only what differs, such as home directory, extra packages and font size.
{
  pkgs,
  userConfig,
  ...
}:
{
  home = {
    username = userConfig.name;

    sessionVariables = {
      EDITOR = "nvim";
      AWS_PROFILE = "dev";
    };

    packages = pkgs.callPackage ./packages.nix { };

    # https://nix-community.github.io/home-manager/release-notes.html
    stateVersion = "24.11";
  };

  fonts.fontconfig.enable = true;

  # Match the interactive Emacs from the dotemacs module (Nix-managed packages).
  services.emacs = {
    enable = true;
    package = pkgs.emacs-dotemacs;
  };

  settings.ghostty.enable = true;

  tools = {
    aws.enable = true;
    dotnet.enable = true;
    git = {
      enable = true;
      userName = userConfig.fullName;
      userEmail = userConfig.email;
      inherit (userConfig) githubUser;
      workspaces = userConfig.gitWorkspaces;
    };
    koji.enable = true;
    obsidian.enable = true;
    tuxedo.enable = true;
  };
}
