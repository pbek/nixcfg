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
  options.homeManager.features = lib.mkOption {
    type = lib.types.attrsOf moduleType;
    default = { };
    description = "Named Home Manager feature modules.";
  };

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
    hokage.programModules = lib.mkOption {
      type = lib.types.attrsOf moduleType;
      default = { };
      description = "Migrated Hokage program modules, keyed by their legacy filenames.";
    };
    hosts = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            directory = lib.mkOption {
              type = lib.types.path;
              description = "Directory containing the host's NixOS and hardware configuration files.";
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
