{ config, ... }:
{
  # Office work PC
  nixos.hosts.gaia = {
    directory = ../../../hosts/gaia;
    profile = config.nixos.profiles.desktop;
  };
}
