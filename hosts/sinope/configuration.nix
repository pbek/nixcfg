# TU HP EliteBook Laptop 840 G5

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, ... }:
{
  nixos.hosts.sinope = {
    hardware = ./hardware-configuration.nix;
    profile = config.nixos.profiles.desktop;
    configuration = {
      imports = [ ];

      # Bootloader.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      # Setup keyfile
      boot.initrd.secrets = {
        "/crypto_keyfile.bin" = null;
      };

      # For testing https://gitlab.tugraz.at/vpu-private/ansible/
      # Multipass got removed, because it's unmaintained
      # virtualisation.multipass.enable = true;
      # Use stable multipass until, because of build issues with the latest version
      # virtualisation.multipass.package = pkgs.stable.multipass;

      # Increase the console font size for kmscon
      services.kmscon.config."font-size" = 18;

      age.identityPaths = [ "/etc/agenix/host-pq.agekey" ];

      hokage = {
        hostName = "sinope";
        tugraz.enable = true;
        languages = {
          cplusplus.enable = false;
          go.enable = false;
        };
        cache.sources = [ "caliban" ];
      };
    };
  };
}
