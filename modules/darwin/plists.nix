{
  config,
  lib,
  ...
}:

with lib;

let
  cfg = config.targets.darwin.plists;

in
{
  options.targets.darwin.plists = mkOption {
    description = "Edits to plists to be made via PlistBuddy";
    type = types.attrsOf types.attrs;
    default = { };
  };

  config = mkIf (cfg != { }) {
    system.activationScripts.postActivation.text =
      let
        enquote = str: "'" + lib.strings.removeSuffix "'" (lib.strings.removePrefix "'" str) + "'";
        wrapPath = str: builtins.concatStringsSep ":" (map enquote (lib.strings.splitString ":" str));
        toValue = obj: if isBool obj then boolToString obj else obj;

        # Activation runs as root ($HOME is /var/root), so target the primary
        # user's home and run PlistBuddy as that user.
        user = config.system.primaryUser;
        inherit (config.users.users.${user}) home;
        asUser = ''launchctl asuser "$(id -u -- ${escapeShellArg user})" sudo --user=${escapeShellArg user} --'';

        toCmd = file: path: value: ''
          $DRY_RUN_CMD ${asUser} /usr/libexec/PlistBuddy -c "Set ${wrapPath path} ${toValue value}" ${escapeShellArg "${home}/${file}"}
        '';
        toCmds = file: settings: concatStrings (mapAttrsToList (toCmd file) settings);
      in
      ''
        ${concatStrings (mapAttrsToList toCmds cfg)}
      '';
  };
}
