{ config, ... }:
{
  # TU ThinkBook Ruxandra
  nixos.hosts.dp09 = {
    directory = ../../../hosts/dp09;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
