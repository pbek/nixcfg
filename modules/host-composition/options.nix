{ lib, ... }:
let
  # deferredModule wraps each value in an import, which changes its position
  # in NixOS's module traversal. Keep these modules unwrapped.
  moduleType = lib.types.addCheck lib.types.raw lib.types.deferredModule.check;
  profileType = lib.types.submodule {
    options = {
      modules = lib.mkOption {
        type = lib.types.listOf moduleType;
        description = "Ordered list of NixOS modules in this profile.";
      };
      specialArgs = lib.mkOption {
        type = lib.types.attrsOf lib.types.raw;
        default = { };
        description = "Additional NixOS module arguments for this profile.";
      };
    };
  };
in
{
  options.nixos = {
    profiles = lib.mkOption {
      type = lib.types.attrsOf profileType;
      default = { };
      description = "Named NixOS base profiles.";
    };
    addons = lib.mkOption {
      type = lib.types.attrsOf moduleType;
      default = { };
      description = "Named optional NixOS modules.";
    };
    hosts = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            hardware = lib.mkOption {
              type = lib.types.path;
              description = "Path to the host's hardware configuration.";
            };
            configuration = lib.mkOption {
              type = moduleType;
              description = "The host-specific NixOS module.";
            };
            profile = lib.mkOption {
              type = profileType;
              description = "Base NixOS profile for the host.";
            };
            extraModules = lib.mkOption {
              type = lib.types.listOf moduleType;
              default = [ ];
              description = "Additional NixOS modules, loaded after the host's configuration files.";
            };
          };
        }
      );
      default = { };
      description = "NixOS host registrations, keyed by flake output name.";
    };
  };
}
