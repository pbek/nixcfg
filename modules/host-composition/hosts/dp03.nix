{ config, ... }:
{
  # TU ThinkBook Andrea
  nixos.hosts.dp03 = {
    directory = ../../../hosts/dp03;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
