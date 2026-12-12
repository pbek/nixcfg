{ config, ... }:
{
  # TU ThinkStation Andrea
  nixos.hosts.dp04 = {
    directory = ../../../hosts/dp04;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
