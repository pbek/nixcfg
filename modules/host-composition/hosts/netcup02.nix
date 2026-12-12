{ config, ... }:
{
  nixos.hosts.netcup02 = {
    directory = ../../../hosts/netcup02;
    profile = config.nixos.profiles.common;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
