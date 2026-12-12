{ config, ... }:
{
  # Asus ROG Ally (using NixOS)
  nixos.hosts.ally2 = {
    directory = ../../../hosts/ally2;
    profile = config.nixos.profiles.desktop;
    extraModules = with config.nixos.profiles; [
      rogAlly
      disko
    ];
  };
}
