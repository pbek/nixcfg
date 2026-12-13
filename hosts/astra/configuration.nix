# Astra TUG VM

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, ... }:
{
  nixos.hosts.astra = {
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

        # Enable Tailscale VPN
        # Use `sudo tailscale up --accept-routes` to connect to the VPN
        # services.tailscale.enable = true;

        environment.systemPackages = with pkgs; [
        ];

        services.kmscon.enable = false;

        age.identityPaths = [ "/etc/agenix/host-pq.agekey" ];

        hokage = {
          hostName = "astra";
          termFontSize = 16.0;
          useGhosttyGtkFix = false;
          programs.hex.enable = false;
          programs.libvirt.role = "guest";
          programs.zerobyte.enable = false;
          cache.sources = [ "caliban" ];
          zfs = {
            enable = true;
            hostId = "4ea35514";
            encrypted = true;
            devNodes = "/dev/disk/by-path";
          };
        };
      };
  };
}
