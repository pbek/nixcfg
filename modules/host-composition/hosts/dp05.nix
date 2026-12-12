{ config, ... }:
{
  # TU ThinkBook Tobias
  nixos.hosts.dp05 = {
    directory = ../../../hosts/dp05;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
