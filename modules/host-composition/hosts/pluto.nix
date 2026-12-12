{ config, ... }:
{
  # Garage PC
  nixos.hosts.pluto = {
    directory = ../../../hosts/pluto;
    profile = config.nixos.profiles.desktop;
  };
}
