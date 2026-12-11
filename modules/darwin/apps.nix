{
  environment.variables = {
    HOMEBREW_NO_ENV_HINTS = "1";
  };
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
      "raycast" # launcher, used instead of Spotlight
    ];

    global.brewfile = true;
    onActivation = {
      cleanup = "zap";
      autoUpdate = true;
      upgrade = true;
      extraFlags = [ "--force" ];
    };
  };
}
