{ config, ... }:
{
  # Server for Alex
  nixos.hosts.moobox01 = {
    directory = ../../../hosts/moobox01;
    profile = config.nixos.profiles.common;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
