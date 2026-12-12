{ config, ... }:
{
  # Asus Vivobook laptop
  nixos.hosts.rhea = {
    directory = ../../../hosts/rhea;
    profile = config.nixos.profiles.desktop;
  };
}
