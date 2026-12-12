{ config, ... }:
{
  # TU work PC
  nixos.hosts.caliban = {
    directory = ../../../hosts/caliban;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
