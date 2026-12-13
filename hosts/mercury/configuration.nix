# Mercury Home01 VM

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running 'nixos-help').

{ config, ... }:
{
  nixos.hosts.mercury = {
    hardware = ./hardware-configuration.nix;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.addons.disko ];
    configuration =
      {
        pkgs,
        ...
      }:

      {
        imports = [
          ./disk-config.zfs.nix
        ];

        environment.systemPackages = with pkgs; [
        ];

        services.kmscon.enable = false;

        age.identityPaths = [ "/etc/agenix/host-pq.agekey" ];

        hokage = {
          hostName = "mercury";
          termFontSize = 16.0;
          zfs = {
            enable = true;
            hostId = "29a6f1f7";
            encrypted = true;
            devNodes = "/dev/disk/by-path";
          };
          programs.libvirt.role = "guest";
          programs.hex.enable = false;
          programs.jetbrains.enable = false;
          programs.openchamber = {
            enable = true;
            user = "omega";
            host = "0.0.0.0";
            port = 3000;
            openFirewall = true;
          };
          cache.sources = [ "home" ];
        };
      };
  };
}
