{
  config,
  inputs,
  system,
  ...
}:
{
  nixos.profiles.desktop = {
    modules = config.nixos.profiles.common.modules ++ [
      config.nixos.addons.plasma
      inputs.nixbit.nixosModules.nixbit
      inputs.zfsguard.nixosModules.default
      (
        { config, lib, ... }:
        {
          networking.networkmanager.settings.connectivity =
            lib.mkIf (config.hokage.role == "desktop" && config.hokage.useInternalInfrastructure)
              {
                enabled = lib.mkDefault true;
                uri = lib.mkDefault "http://nmcheck.gnome.org/check_network_status.txt";
                interval = lib.mkDefault 300;
              };
        }
      )
    ];
    specialArgs = {
      inherit system;
      inherit (inputs) nix-jetbrains-plugins;
    };
  };
}
