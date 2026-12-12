{ config, ... }:
{
  # TUG VM
  nixos.hosts.astra = {
    directory = ../../../hosts/astra;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
