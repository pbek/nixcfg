# home01 server
{ config, ... }:
{
  nixos.hosts.home01 = {
    hardware = ./hardware-configuration.nix;
    profile = config.nixos.profiles.serverHome;
    extraModules = [
      config.nixos.addons.disko
      config.nixos.addons.determinateNix
    ];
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
          nameservers = [ "192.168.1.1" ];
          defaultGateway = "192.168.1.1";

          interfaces.enp3s0 = {
            ipv4.addresses = [
              {
                address = "192.168.1.115";
                prefixLength = 24;
              }
            ];
          };

          # Add local hostname to /etc/hosts so that it can be resolved for the binary cache
          hosts = {
            "192.168.1.115" = [ "home01.lan" ];
            "192.168.1.103" = [ "camerapi.lan" ];
          };

          # SSH is already enabled by the server-common mixin
          firewall = {
            allowedTCPPorts = [
              53 # DNS
              80 # HTTP
              443 # HTTPS
              1234 # Homepage
              1880 # Node-RED Web UI
              1883 # MQTT
              2048 # Homematic
              2049 # Homematic
              4533 # Navidrome
              8010 # LangugeTool
              8086 # InfluxDB
              8087 # Chronograf
              3000 # Grafana
              4141 # Copilot API
              8090 # Tasmoadmin
              8070 # Calibre Web
              13378 # Audiobookshelf
              8200 # Photoprism
              8400 # Restic Rest Server
              8500 # Speedtest Tracker
              8501 # ncps Nix Cache Proxy Server
              8050 # Attic
              8282 # Nix-Cache
              8383 # Zigbee2MQTT
              8384 # Zigbee2MQTT2
              20211 # NetAlertX
            ];
            allowedUDPPorts = [
              53 # DNS
              67 # DHCP
              443 # HTTPS
              2048 # Homematic
              2049 # Homematic
            ];
          };
        };

        # Increase ulimit for influxdb
        security.pam.loginLimits = [
          {
            domain = "*";
            type = "soft";
            item = "nofile";
            value = "8192";
          }
        ];

        # Enable Fwupd
        # https://wiki.nixos.org/wiki/Fwupd
        services.fwupd.enable = true;

        # Enable Netbird Wireguard VPN service
        services.netbird.enable = true;

        # Enable Tailscale VPN
        # Use `sudo tailscale up --advertise-exit-node --advertise-routes=192.168.1.0/24`
        # But did cause DNS troubles in docker containers!
        #  services.tailscale.enable = true;
        #  services.tailscale.useRoutingFeatures = "both";

        # Enable Nix-Cache
        # See ./README.md
        services.nix-serve = {
          enable = true;
          package = pkgs.nix-serve-ng;
          secretKeyFile = "/etc/cache-priv-key.pem";
          openFirewall = true;
        };

        # https://github.com/kalbasit/ncps?tab=readme-ov-file#-installation
        services.ncps = {
          enable = true;
          cache = {
            hostName = "home01.lan";
            maxSize = "50G";
            lru.schedule = "0 2 * * *"; # Clean up daily at 2 AM
            upstream = {
              urls = [
                "https://cache.nixos.org"
                "https://nix-community.cachix.org"
                "https://devenv.cachix.org"
                "https://pbek-nixcfg-devenv.cachix.org"
                "https://qownnotes-devenv.cachix.org"
                "https://nix-cache.qownnotes.org/main"
                "https://nix-cache.qownnotes.org/qownnotes"
              ];
              publicKeys = [
                "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
                "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
                "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
                "pbek-nixcfg-devenv.cachix.org-1:jBmtCC3qOgMZ9I88GwjDi4xwKb6zp1ubaqXWKpnmpvA="
                "qownnotes-devenv.cachix.org-1:gEGugDzR0Kub5sNjWAnE9Om6ECgTNacR4fXOvQ8ZZrc="
                "main:WYsIaF+ItMNE9Xt976bIGKSKp9jaaVeTzYlfqQqpP28="
                "qownnotes:7hN006Z7xgK5v97WKFo9u3qcVbZIXHtFmPPM3NPERpM="
              ];
            };
          };
        };

        nix.settings = {
          max-jobs = 1;
          cores = 2;
        };

        # Forge evaluates the flake, but the Nix daemon runs the builders.
        # Give them a shared budget so a large build cannot crowd out Docker.
        systemd.slices."system-nixbuild".sliceConfig = {
          MemoryHigh = "4G";
          MemoryMax = "5G";
          MemorySwapMax = "512M";
        };

        systemd.services = {
          nix-daemon.serviceConfig.Slice = "system-nixbuild.slice";
          nixhostforge.serviceConfig = {
            Slice = "system-nixbuild.slice";
            # A killed build subprocess should not restart the scheduler.
            OOMPolicy = "continue";
          };

          #    nixcfg-autobuild = {
          #      description = "Timer for automated NixOS configuration build";
          #      path = [
          #        pkgs.nixos-rebuild
          #      ];
          #      script = ''
          #        nixos-rebuild build --flake github:pbek/nixcfg#venus
          #        nixos-rebuild build --flake github:pbek/nixcfg#gaia
          #        nixos-rebuild build --flake github:pbek/nixcfg#pluto
          #      '';
          #      serviceConfig = {
          #        User = "root";
          #      };
          #      # https://www.freedesktop.org/software/systemd/man/latest/systemd.time.html
          #      # Use `systemd-analyze calendar "*-*-* 5,7,8,9,12,15,16,18,21:00:00"` to test
          #      startAt = "*-*-* 5,7,8,9,12,15,16,18,21:00:00";
          #    };

          # Monitor Wireguard UDP port 51821 on camerapi.lan and report to Uptime Kuma
          camerapi-wireguard-monitor = {
            description = "Monitor Wireguard on camerapi.lan";
            path = with pkgs; [
              nmap
              curl
            ];
            script = ''
              #!/bin/bash
              set -e

              UPTIME_KUMA_URL="http://cicinas2.lan:8130/api/push/HeUH8QHFMsj0yZZEqB8wuutNqCUQBoFz"

              # Test UDP port 51821 on camerapi.lan using nmap
              if timeout 30 nmap -sU -p 51821 -Pn -n --reason camerapi.lan | grep -q "51821/udp open"; then
                # Port is open - send success status
                curl -s "$UPTIME_KUMA_URL?status=up&msg=UDP_51821_Open&ping=0" || true
                echo "Port 51821/udp is open on camerapi.lan - reported success to Uptime Kuma"
              else
                # Port is closed or filtered - send failure status
                curl -s "$UPTIME_KUMA_URL?status=down&msg=UDP_51821_Closed&ping=0" || true
                echo "Port 51821/udp is closed/filtered on camerapi.lan - reported failure to Uptime Kuma"
              fi
            '';
            serviceConfig = {
              User = "root";
            };
            # Run every 10 minutes
            startAt = "*:0/10";
          };
        };

        environment.systemPackages = with pkgs; [
        ];

        hokage = {
          programs.libvirt.enable = true;
          programs.copilot-api.enable = true;
          services.nixhostforge = {
            enable = true;
            concurrency = 1;
            retentionDays = 14;
          };
          zfs.hostId = "daafda01";
          cache.sources = [ "home" ];
        };
      };
  };
}
