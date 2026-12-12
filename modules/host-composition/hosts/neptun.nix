{ config, ... }:
{
  # MacBook
  nixos.hosts.neptun = {
    directory = ../../../hosts/neptun;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
