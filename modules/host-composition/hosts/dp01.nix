{ config, ... }:
{
  # TU "Guest" HP EliteBook 840 G5
  nixos.hosts.dp01 = {
    directory = ../../../hosts/dp01;
    profile = config.nixos.profiles.desktop;
  };
}
