{ config, ... }:
{
  # Home PC Shiva
  nixos.hosts.dp10 = {
    directory = ../../../hosts/dp10;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
