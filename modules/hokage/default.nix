args@{
  config,
  lib,
  pkgs,
  ...
}:
let
  features = lib.evalModules { modules = [ ../features ]; };
in
import ./lib/module.nix { featureModules = features.config.nixos.hokage.features; } (
  args // { inherit config lib pkgs; }
)
