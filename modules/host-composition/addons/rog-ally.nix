{ inputs, ... }:
{
  nixos.addons.rogAllyHardware = inputs.nixos-hardware.nixosModules.asus-ally-rc71l;
}
