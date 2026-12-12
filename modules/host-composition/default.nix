{
  inputs,
  system,
  allOverlays,
  commonArgs,
}:
let
  inherit (inputs.nixpkgs) lib;
  evaluated = lib.evalModules {
    modules = builtins.filter (path: path != ./default.nix && lib.hasSuffix ".nix" (toString path)) (
      lib.filesystem.listFilesRecursive ./.
    );
    specialArgs = { inherit inputs system allOverlays; };
  };
in
lib.mapAttrs (
  _: host:
  lib.nixosSystem {
    inherit system;
    modules = [
      host.profile
      (host.directory + "/hardware-configuration.nix")
      (host.directory + "/configuration.nix")
    ]
    ++ host.extraModules;
    specialArgs = commonArgs;
  }
) evaluated.config.nixos.hosts
