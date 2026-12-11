# The single list of nixpkgs overlays, shared by every config: the darwin
# system (whose pkgs home-manager reuses via useGlobalPkgs) and the standalone
# linux home-manager config. Keep both in sync by adding overlays here only.
inputs: [
  inputs.nur.overlays.default
  inputs.emacs-overlay.overlays.default
  inputs.dotemacs.overlays.default
  inputs.nix-nvim.overlays.default
  inputs.claude-code.overlays.default
]
