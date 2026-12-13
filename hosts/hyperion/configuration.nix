# Acer Aspire 5 Laptop

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, ... }:
{
  nixos.hosts.hyperion = {
    hardware = ./hardware-configuration.nix;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.addons.disko ];
    configuration = {
      imports = [
        ./disk-config.zfs.nix
      ];

      age.identityPaths = [ "/etc/agenix/host-pq.agekey" ];

      hokage = {
        hostName = "hyperion";
        lowBandwidth = true;
        useGhosttyGtkFix = false;
        cache.sources = [ "home" ];

        zfs = {
          enable = true;
          hostId = "dbbfda01";
        };
      };
    };
  };
}
