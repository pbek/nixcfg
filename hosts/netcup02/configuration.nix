# netcup02 Netcup server
{ config, ... }:
{
  nixos.hosts.netcup02 = {
    hardware = ./hardware-configuration.nix;
    profile = config.nixos.profiles.common;
    extraModules = [ config.nixos.addons.disko ];
    configuration = {
      imports = [
        ./disk-config.zfs.nix
      ];

      networking = {
        # ssh is already enabled by the server-common mixin
        firewall = {
          allowedTCPPorts = [
            25 # SMTP
            80 # HTTP
            443 # HTTPS
            587 # SMTP
          ];
        };
      };

      # Enable Netbird Wireguard VPN service
      services.netbird.enable = true;

      services.rustdesk-server = {
        enable = true;
        openFirewall = true;
        signal.relayHosts = [ "rustdesk.bekerle.com" ];
      };

      hokage = {
        hostName = "netcup02";
        role = "server-remote";
        zfs = {
          hostId = "dafdad02";
          # Reduce memory usage
          arcMax = 300 * 1024 * 1024;
          devNodes = "/dev/disk/by-path";
        };
      };
    };
  };
}
