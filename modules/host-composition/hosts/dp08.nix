{ config, ... }:
{
  # TU Gaming Station - ThinkCentre M720q
  nixos.hosts.dp08 = {
    directory = ../../../hosts/dp08;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
