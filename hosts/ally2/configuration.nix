# Asus Rog Ally (using NixOS)

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, ... }:
{
  nixos.hosts.ally2 = {
    hardware = ./hardware-configuration.nix;
    profile = config.nixos.profiles.rogAlly;
    extraModules = with config.nixos.addons; [
      rogAllyHardware
      disko
    ];
    configuration = { pkgs, ... }: {
      imports = [
        ./disk-config.zfs.nix
      ];

      boot.initrd.secrets = {
        "/crypto_keyfile.bin" = null;
      };

      boot.loader.grub = {
        font = "${pkgs.dejavu_fonts}/share/fonts/truetype/DejaVuSansMono.ttf";
        fontSize = 28;
      };

      # Use larger console text for Bootvine during startup and shutdown.
      boot.kernelParams = [ "fbcon=font:TER16x32" ];

      services.bootvine.enable = true;

      hokage = {
        zfs.hostId = "decfda01";
      };
    };
  };
}
