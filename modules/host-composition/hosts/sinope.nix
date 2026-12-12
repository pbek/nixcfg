{ config, ... }:
{
  # TU HP EliteBook 840 G5
  nixos.hosts.sinope = {
    directory = ../../../hosts/sinope;
    profile = config.nixos.profiles.desktop;
  };
}
