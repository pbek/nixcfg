{ config, ... }:
{
  # TU ThinkBook Shiva
  nixos.hosts.dp06 = {
    directory = ../../../hosts/dp06;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
