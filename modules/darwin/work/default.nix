{
  imports = [
    ./aws.nix
    ../../shared/secureEnv/onePassword.nix
    ../../shared/work.nix
    ../home-manager.nix
  ];

  # docker-login: needs the `ecr` AWS profile defined in ./aws.nix.
  tools.docker.enable = true;
}
