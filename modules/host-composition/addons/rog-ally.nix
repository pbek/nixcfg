{ inputs, ... }:
{
  nixos.addons.rogAlly = inputs.nixos-hardware.nixosModules.asus-ally-rc71l;
}
