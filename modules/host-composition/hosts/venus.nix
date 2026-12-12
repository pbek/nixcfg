{ config, ... }:
{
  # Living room PC
  nixos.hosts.venus = {
    directory = ../../../hosts/venus;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.addons.disko ];
  };
}
