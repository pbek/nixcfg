# PC Garage

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, ... }:
{
  nixos.hosts.pluto = {
    hardware = ./hardware-configuration.nix;
    profile = config.nixos.profiles.desktop;
    configuration = {
      imports = [ ];

      # Bootloader.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;
      # System can't boot otherwise; needs reinstall with ZFS.
      boot.kernelParams = [ "fsck.mode=skip" ];

      # https://wiki.nixos.org/wiki/steam
      #  programs.steam = {
      #    enable = true;
      #    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
      #    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
      #  };

      age.identityPaths = [ "/etc/agenix/host-pq.agekey" ];

      hokage = {
        lowBandwidth = true;
        useGhosttyGtkFix = false;
        cache.sources = [ "home" ];
        programs.jetbrains.enable = false;
      };
    };
  };
}
