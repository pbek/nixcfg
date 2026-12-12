{ config, ... }:
{
  # Netcup server
  nixos.hosts.netcup01 = {
    directory = ../../../hosts/netcup01;
    profile = config.nixos.profiles.common;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
