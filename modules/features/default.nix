{ lib, ... }:
let
  # Keep the NixOS modules unwrapped to preserve their order within Hokage.
  moduleType = lib.types.addCheck lib.types.raw lib.types.deferredModule.check;
  moduleSet = lib.types.attrsOf moduleType;
  group =
    description:
    lib.mkOption {
      type = moduleSet;
      default = { };
      inherit description;
    };
in
{
  imports = builtins.filter (path: path != ./default.nix && lib.hasSuffix ".nix" (toString path)) (
    lib.filesystem.listFilesRecursive ./.
  );

  options = {
    homeManager.features = group "Named Home Manager feature modules.";
    nixos.hokage.features = {
      system = group "Hokage system features.";
      languages = group "Hokage language features.";
      programs = group "Hokage program features.";
    };
  };
}
