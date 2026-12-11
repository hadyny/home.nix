{
  pkgs,
  config,
  lib,
  ...
}:

with lib;

let
  cfg = config.tools.dotnet;

  dotnet-env =
    with pkgs.dotnetCorePackages;
    combinePackages [
      sdk_8_0
      sdk_9_0
      sdk_10_0
    ];

  lazydotnet = pkgs.buildDotnetGlobalTool {
    pname = "lazydotnet";
    version = "0.9.1";
    nugetHash = "sha256-n9mI5K6/lB+un1pF//uq9lblvgyeaSP9gkIPIavloA8=";
    dotnet-sdk = pkgs.dotnetCorePackages.sdk_10_0;
    dotnet-runtime = pkgs.dotnetCorePackages.runtime_10_0;
  };

  # NuGet.Config written directly, with the same content `dotnet nuget add
  # source ... --store-password-in-clear-text` produces (nuget.org kept as the
  # first source). Source names become XML element names, so they're checked
  # by the assertion below.
  validSourceName = name: builtins.match "[A-Za-z_][A-Za-z0-9._-]*" name != null;

  nugetConfig =
    nugetSources:
    let
      attr = lib.escapeXML;
      sources = concatStrings (
        mapAttrsToList (name: s: ''
          <add key="${attr name}" value="${attr s.url}" />
        '') nugetSources
      );
      credentials = concatStrings (
        mapAttrsToList (name: s: ''
          <${name}>
            <add key="Username" value="${attr s.userName}" />
            <add key="ClearTextPassword" value="${attr s.password}" />
          </${name}>
        '') nugetSources
      );
    in
    pkgs.writeText "NuGet.Config" ''
      <?xml version="1.0" encoding="utf-8"?>
      <configuration>
        <packageSources>
          <add key="nuget.org" value="https://api.nuget.org/v3/index.json" protocolVersion="3" />
          ${sources}
        </packageSources>
        <packageSourceCredentials>
          ${credentials}
        </packageSourceCredentials>
      </configuration>
    '';
in
{
  options.tools.dotnet = {
    enable = mkEnableOption "Enable dotnet";

    nugetSources = mkOption {
      type = types.attrsOf (
        types.submodule {
          options = {
            url = mkOption { type = types.str; };
            userName = mkOption { type = types.str; };
            password = mkOption {
              type = types.str;
              description = ''
                Use a `%ENV_VAR%` reference (see secureEnv.onePassword), never
                a real password: this file ends up in the world-readable
                /nix/store.
              '';
            };
          };
        }
      );
      default = { };
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = all validSourceName (attrNames cfg.nugetSources);
        message = "tools.dotnet.nugetSources: names must be valid XML element names (letters, digits, . _ -; not starting with a digit).";
      }
    ];

    home = {
      packages = [
        dotnet-env
        pkgs.csharprepl
        lazydotnet
      ];
      sessionPath = [ "$HOME/.dotnet/tools" ];
      sessionVariables = {
        DOTNET_ROOT = "${dotnet-env}/share/dotnet";
      };
      file = lib.mkIf (cfg.nugetSources != { }) {
        ".nuget/NuGet/NuGet.Config".source = nugetConfig cfg.nugetSources;
      };
    };
  };
}
