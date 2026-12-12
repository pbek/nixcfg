{ config, ... }:
{
  # TU ThinkBook Vici
  nixos.hosts.dp11 = {
    directory = ../../../hosts/dp11;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
