# TU Thinkbook Andrea

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, ... }:
{
  nixos.hosts.dp03 = {
    hardware = ./hardware-configuration.nix;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.addons.disko ];
    configuration =
      {
        config,
        pkgs,
        ...
      }:
      let
        inherit (config.hokage) userLogin;
      in
      {
        imports = [
          ./disk-config.zfs.nix
        ];

        environment.systemPackages = with pkgs; [
          thunderbird
          spotify
          inkscape
        ];

        programs.evolution = {
          enable = true;
          plugins = [ pkgs.evolution-ews ];
        };

        users.users.${userLogin} = {
          openssh.authorizedKeys.keys = [
            # Access from Andrea's Windows laptop
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBsfSls4gUUD037GUdVCETkkBBW1+MVFY2Q/vnt6AVeF tugraz\krautfleckerl@vpu-nb-99"
          ];
        };

        hokage = {
          hostName = "dp03";
          userLogin = "dp";
          userNameLong = "Andrea Ortner";
          userNameShort = "Andrea";
          userEmail = "andrea.ortner@tugraz.at";
          tugraz.enableExternal = true;
          gaming = {
            enable = true;
          };

          zfs = {
            enable = true;
            hostId = "dccada03";
            poolName = "calroot";
          };
        };
      };
  };
}
