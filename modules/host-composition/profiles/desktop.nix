{
  config,
  inputs,
  system,
  ...
}:
{
  nixos.profiles.desktop = {
    modules = config.nixos.profiles.common.modules ++ [
      { home-manager.sharedModules = [ inputs.plasma-manager.homeModules.plasma-manager ]; }
      inputs.nixbit.nixosModules.nixbit
      inputs.uncrash.nixosModules.uncrash
      inputs.zfsguard.nixosModules.default
    ];
    specialArgs = {
      inherit system;
      inherit (inputs) nix-jetbrains-plugins;
    };
  };
}
