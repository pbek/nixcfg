{ inputs, ... }:
{
  nixos.profiles.rogAlly = inputs.nixos-hardware.nixosModules.asus-ally-rc71l;
}
