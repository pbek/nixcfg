{ config, ... }:
{
  nixos.hosts.mercury = {
    directory = ../../../hosts/mercury;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
