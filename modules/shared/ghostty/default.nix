{
  config,
  lib,
  ...
}:

with lib;

let
  # Use a custom namespace for cross-platform ghostty config
  cfg = config.settings.ghostty;
in
{
  options.settings.ghostty = {
    enable = mkEnableOption "Enable Ghostty terminal emulator";

    fontFamily = mkOption {
      type = types.str;
      default = "Maple Mono NF";
      description = "Font family to use in Ghostty";
    };

    fontFamilyItalic = mkOption {
      type = types.str;
      default = "Maple Mono NF";
      description = "Italic font family to use in Ghostty (the italic faces of the same family)";
    };

    fontFamilyBold = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Bold font family to use in Ghostty (defaults to fontFamily when null)";
    };

    fontFamilyBoldItalic = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Bold-italic font family to use in Ghostty (defaults to fontFamilyItalic when null)";
    };

    fontFeatures = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Font feature settings to apply (e.g. ligature/stylistic-set OpenType features)";
    };

    fontSize = mkOption {
      type = types.int;
      default = 15;
      description = "Font size to use in Ghostty";
    };

    fontThicken = mkOption {
      type = types.bool;
      default = true;
      description = "Enable font thickening";
    };

    fontThickenStrength = mkOption {
      type = types.int;
      default = 168;
      description = "Font thickening strength (0-255)";
    };

    adjustCellHeight = mkOption {
      type = types.str;
      default = "5%";
      description = "Adjust cell height";
    };

    theme = mkOption {
      type = types.str;
      default = "light:\"Catppuccin Latte\",dark:\"Catppuccin Mocha\"";
      description = "Theme configuration";
    };

    windowPaddingX = mkOption {
      type = types.int;
      default = 20;
      description = "Horizontal window padding";
    };

    windowPaddingY = mkOption {
      type = types.int;
      default = 20;
      description = "Vertical window padding";
    };

    macosOptionAsAlt = mkOption {
      type = types.bool;
      default = true;
      description = "Use Option key as Alt on macOS";
    };

    shellIntegrationFeatures = mkOption {
      type = types.listOf types.str;
      default = [
        "ssh-env"
        "ssh-terminfo"
      ];
      description = ''
        Extra Ghostty shell integration features. Unlisted features keep
        Ghostty's defaults. ssh-terminfo installs Ghostty's terminfo on hosts
        you SSH to, and ssh-env falls back to TERM=xterm-256color where that
        isn't possible, so TERM can stay xterm-ghostty locally.
      '';
    };

    command = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Command to run instead of the default shell";
    };
  };

  config = mkIf cfg.enable {
    home.file.".config/ghostty/config".text = ''
      font-family = "${cfg.fontFamily}"
      font-family-italic = "${cfg.fontFamilyItalic}"
      font-family-bold = "${if cfg.fontFamilyBold != null then cfg.fontFamilyBold else cfg.fontFamily}"
      font-family-bold-italic = "${
        if cfg.fontFamilyBoldItalic != null then cfg.fontFamilyBoldItalic else cfg.fontFamilyItalic
      }"
      ${concatMapStringsSep "\n" (feature: "font-feature = ${feature}") cfg.fontFeatures}
      font-size = ${toString cfg.fontSize}
      font-thicken = ${boolToString cfg.fontThicken}
      font-thicken-strength = ${toString cfg.fontThickenStrength}
      adjust-cell-height = ${cfg.adjustCellHeight}
      theme = ${cfg.theme}
      window-padding-x = ${toString cfg.windowPaddingX}
      window-padding-y = ${toString cfg.windowPaddingY}
      macos-option-as-alt = ${boolToString cfg.macosOptionAsAlt}
      ${optionalString (
        cfg.shellIntegrationFeatures != [ ]
      ) "shell-integration-features = ${concatStringsSep "," cfg.shellIntegrationFeatures}"}
      ${optionalString (cfg.command != null) "command = ${cfg.command}"}
      keybind = alt+left=unbind
      keybind = alt+right=unbind
    '';
  };
}
