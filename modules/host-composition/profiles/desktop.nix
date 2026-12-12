{
  config,
  inputs,
  system,
  ...
}:
{
  nixos.profiles.desktop = {
    imports = [
      config.nixos.profiles.common
      { home-manager.sharedModules = [ inputs.plasma-manager.homeModules.plasma-manager ]; }
      inputs.nixbit.nixosModules.nixbit
      inputs.uncrash.nixosModules.uncrash
      inputs.zfsguard.nixosModules.default
    ];
    _module.args = {
      inherit system;
      inherit (inputs) nix-jetbrains-plugins;
    };
  };
}
