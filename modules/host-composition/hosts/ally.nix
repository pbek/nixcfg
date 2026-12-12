{ config, ... }:
{
  # Asus ROG Ally (usually using Windows)
  nixos.hosts.ally = {
    directory = ../../../hosts/ally;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.profiles.rogAlly ];
  };
}
