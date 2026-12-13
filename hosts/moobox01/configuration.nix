# moobox01 Netcup server
{ config, ... }:
{
  nixos.hosts.moobox01 = {
    hardware = ./hardware-configuration.nix;
    profile = config.nixos.profiles.common;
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

        networking = {
          # SSH is already enabled by the server-common mixin
          firewall = {
            allowedTCPPorts = [
              80 # HTTP
              443 # HTTPS
            ];
            allowedUDPPorts = [
              443 # HTTPS
            ];
          };
        };

        environment.systemPackages = with pkgs; [
        ];

        hokage = {
          hostName = "moobox01";
          role = "server-remote";
          userLogin = "cow";
          userNameLong = "cow";
          userNameShort = "cow";
          userEmail = "cow@cow";
          useSecrets = false;
          useInternalInfrastructure = false;
          zfs = {
            hostId = "dacdad01";
            devNodes = "/dev/disk/by-path";
          };
        };
      };
  };
}
