{ config, ... }:
{
  # Acer Aspire 5 laptop
  nixos.hosts.hyperion = {
    directory = ../../../hosts/hyperion;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
