{ lib, ... }:
{
  options.nixos = {
    profiles = lib.mkOption {
      type = lib.types.attrsOf lib.types.deferredModule;
      default = { };
      description = "Named NixOS modules that hosts can compose.";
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
              type = lib.types.deferredModule;
              description = "Base NixOS profile for the host.";
            };
            extraModules = lib.mkOption {
              type = lib.types.listOf lib.types.deferredModule;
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
