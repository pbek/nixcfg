{ inputs, ... }:
{
  nixos.addons.plasma =
    { config, lib, ... }:
    {
      # Ally and headless configurations can still leave full Plasma disabled.
      hokage.plasma.enable = lib.mkDefault config.hokage.useGraphicalSystem;
      home-manager.sharedModules = [ inputs.plasma-manager.homeModules.plasma-manager ];
    };
}
