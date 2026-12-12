{ config, ... }:
{
  # Home server
  nixos.hosts.home01 = {
    directory = ../../../hosts/home01;
    profile = config.nixos.profiles.common;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
