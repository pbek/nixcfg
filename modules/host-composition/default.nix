{
  inputs,
  system,
  allOverlays,
  commonArgs,
}:
let
  inherit (inputs.nixpkgs) lib;
  hostsDir = ../../hosts;
  hostModules = builtins.filter builtins.pathExists (
    lib.mapAttrsToList (name: _: hostsDir + "/${name}/configuration.nix") (
      lib.filterAttrs (_: type: type == "directory") (builtins.readDir hostsDir)
    )
  );
  evaluated = lib.evalModules {
    modules = [
      ../features
    ]
    ++ hostModules
    ++ builtins.filter (path: path != ./default.nix && lib.hasSuffix ".nix" (toString path)) (
      lib.filesystem.listFilesRecursive ./.
    );
    specialArgs = { inherit inputs system allOverlays; };
  };
in
lib.mapAttrs (
  hostName: host:
  lib.nixosSystem {
    inherit system;
    modules =
      host.profile.modules
      ++ [
        { hokage.hostName = lib.mkDefault hostName; }
        host.hardware
        host.configuration
      ]
      ++ host.extraModules;
    specialArgs = commonArgs // host.profile.specialArgs;
  }
) evaluated.config.nixos.hosts
