{ inputs, ... }:
{
  nixos.profiles.disko = inputs.disko.nixosModules.disko;
}
