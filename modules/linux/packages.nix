{ pkgs, ... }:
with pkgs;
[
  _1password-gui
  brave
  gcc # not on darwin: it would shadow Xcode's clang/cc
]
