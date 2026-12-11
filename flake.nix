{
  description = "Nix home-manager config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin.url = "github:LnL7/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-nvim = {
      url = "github:hadyny/nix-nvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dotemacs = {
      url = "github:hadyny/.emacs.d";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # claude-code and devenv deliberately keep their own nixpkgs: their
    # binary caches (claude-code.cachix.org, devenv.cachix.org) are built
    # against it, so following ours would mean building them locally.
    claude-code.url = "github:sadjow/claude-code-nix";
    devenv.url = "github:cachix/devenv";
  };

  outputs =
    inputs@{
      self,
      nix-darwin,
      home-manager,
      nixpkgs,
      ...
    }:
    let
      # User configuration - define your user details here
      userConfig = {
        name = "hadyn";
        fullName = "Hadyn Youens";
        email = "hadyn@youens.nz";

        # Git-specific configurations
        githubUser = "hadyny";
        gitWorkspaces = {
          "src/ep" = {
            user = {
              email = "hadyn.youens@educationperfect.com";
              name = userConfig.fullName;
            };
            core = {
              autocrlf = "input";
            };
          };
        };
      };
    in
    {
      darwinConfigurations."Hadyns-MacBook-Pro" = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs userConfig; };
        modules = [
          home-manager.darwinModules.home-manager
          {
            home-manager = {
              # Reuse the system pkgs (overlays + allowUnfree from
              # hosts/darwin) instead of evaluating a second nixpkgs.
              useGlobalPkgs = true;
              useUserPackages = true;
              users.${userConfig.name} = ./modules/darwin/work;
              extraSpecialArgs = { inherit inputs userConfig; };
            };
          }
          ./hosts/darwin/work
        ];
      };

      # Standalone home-manager for any Linux system (no NixOS required)
      homeConfigurations.${userConfig.name} = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          system = "aarch64-linux";
          config.allowUnfree = true;
          overlays = import ./overlays inputs;
        };
        extraSpecialArgs = { inherit inputs userConfig; };
        modules = [
          ./modules/linux/home-manager.nix
        ];
      };

      # `nix flake check --impure` runs these. The pre-push hook in devenv.nix
      # calls that command. It builds only the current system's checks; the
      # other system's checks are evaluated but skipped.
      checks = {
        aarch64-darwin.darwin-system =
          self.darwinConfigurations."Hadyns-MacBook-Pro".config.system.build.toplevel;
        aarch64-linux.home-manager = self.homeConfigurations.${userConfig.name}.activationPackage;
      };

      formatter = {
        aarch64-darwin = nixpkgs.legacyPackages.aarch64-darwin.nixfmt-tree;
        aarch64-linux = nixpkgs.legacyPackages.aarch64-linux.nixfmt-tree;
        x86_64-darwin = nixpkgs.legacyPackages.x86_64-darwin.nixfmt-tree;
        x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
      };

      devShells = nixpkgs.lib.genAttrs [ "aarch64-darwin" "aarch64-linux" ] (system: {
        default = inputs.devenv.lib.mkShell {
          inherit inputs;
          pkgs = nixpkgs.legacyPackages.${system};
          modules = [ ./devenv.nix ];
        };
      });

    };
}
