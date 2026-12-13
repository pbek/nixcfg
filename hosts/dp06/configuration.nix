# TU Thinkbook Shiva

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, ... }:
{
  nixos.hosts.dp06 = {
    hardware = ./hardware-configuration.nix;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.addons.disko ];
    configuration = {
      imports = [
        ./shiva.nix
      ];

      hokage = {
        hostName = "dp06";
        zfs.hostId = "79a86a3b";
      };
    };
  };
}
