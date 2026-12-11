{
  pkgs,
  config,
  lib,
  ...
}:

with lib;

let
  cfg = config.tools.docker;

  aws = "${pkgs.awscli2}/bin/aws";

  dockerLoginScript = pkgs.writeShellScriptBin "docker-login" ''
    set -euo pipefail

    echo "🐳 Logging into AWS ECR..."
    if ! ${aws} sts get-caller-identity --profile ecr >/dev/null 2>&1; then
      echo "❌ AWS authentication required. Please log in using: aws sso login --profile dev"
      echo -n "Would you like to log in now? (y/N): "
      read -r response
      
      if [[ "$response" =~ ^[Yy]([Ee][Ss])?$ ]]; then
        echo "🔑 Logging in to AWS SSO..."
        if ${aws} sso login --profile dev; then
          echo "✅ Successfully logged into AWS SSO!"
        else
          echo "❌ Failed to log into AWS SSO"
          exit 1
        fi
      else
        echo "❌ AWS authentication required to proceed"
        exit 1
      fi
    else
      echo "✅ AWS authentication verified"
    fi

    echo "🔐 Getting ECR login token and logging into Docker..."
    if ${aws} ecr get-login-password --region ap-southeast-2 --profile ecr | ${pkgs.docker}/bin/docker login --username AWS --password-stdin 058337015204.dkr.ecr.ap-southeast-2.amazonaws.com >/dev/null; then
      echo "✅ Successfully logged into AWS ECR!"
    else
      echo "❌ Failed to log into AWS ECR"
      exit 1
    fi
  '';
in
{
  # Only the script: the docker CLI comes from Colima (modules/darwin/colima.nix)
  # and the aws CLI plus the `ecr` profile from tools.aws.
  options.tools.docker = {
    enable = mkEnableOption "the docker-login helper for the EP ECR registry";
  };

  config = mkIf cfg.enable {
    home.packages = [ dockerLoginScript ];
  };
}
