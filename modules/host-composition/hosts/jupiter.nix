{ config, ... }:
{
  # Asus laptop
  nixos.hosts.jupiter = {
    directory = ../../../hosts/jupiter;
    profile = config.nixos.profiles.desktop;
  };
}
