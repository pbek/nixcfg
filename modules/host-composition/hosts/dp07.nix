{ config, ... }:
{
  # TU Lenovo Yoga Pro 9i Arslan
  nixos.hosts.dp07 = {
    directory = ../../../hosts/dp07;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.disko ];
  };
}
