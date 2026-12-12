{ config, ... }:
let
  trippy = import ../../features/trippy.nix;
in
{
  homeManager.features.trippy = trippy.homeManager;
  nixos.hokage.programModules."trippy.nix" = trippy.nixos config.homeManager.features.trippy;
}
