{ inputs, ... }:
{
  nixos.addons.disko = inputs.disko.nixosModules.disko;
}
