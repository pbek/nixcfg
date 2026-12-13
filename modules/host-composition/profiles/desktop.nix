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
      inputs.uncrash.nixosModules.uncrash
      inputs.zfsguard.nixosModules.default
    ];
    specialArgs = {
      inherit system;
      inherit (inputs) nix-jetbrains-plugins;
    };
  };
}
