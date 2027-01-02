# Gaia Office Work PC

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, ... }:
{
  nixos.hosts.gaia = {
    hardware = ./hardware-configuration.nix;
    profile = config.nixos.profiles.desktop;
    extraModules = [ config.nixos.addons.determinateNix ];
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
        imports = [ ];

        # Allow evaluating packages marked broken at eval time (e.g. gtk2, needed by
        # bitscope, https://github.com/NixOS/nixpkgs/issues/410814)
        nixpkgs.config.problems.handlers."gtk+".broken = "warn";

        # Limit I/O contention with system services during local rebuilds.
        nix.settings = {
          max-jobs = 2;
          cores = 6;
          max-substitution-jobs = 4;
        };

        # Bootloader.
        boot.loader.systemd-boot.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;
        boot.loader.efi.efiSysMountPoint = "/boot/efi";

        # Reduce boot console noise from harmless firmware ACPI messages.
        boot.consoleLogLevel = 3;

        # Setup keyfile
        boot.initrd.secrets = {
          "/crypto_keyfile.bin" = null;
        };

        # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

        services.avahi.nssmdns4 = true;
        # Samsung printer driver for ML-1710
        services.printing.drivers = [ pkgs.splix ];

        environment.systemPackages = with pkgs; [
          calibre
          arduino-ide
          g810-led # Logitech G213 keyboard
          kdePackages.kdialog
          #    bitscope.meter
          #    bitscope.dso
          #    bitscope.logic
          (pkgs.callPackage ../../pkgs/bitscope/packages.nix { }).meter
          (pkgs.callPackage ../../pkgs/bitscope/packages.nix { }).dso
          (pkgs.callPackage ../../pkgs/bitscope/packages.nix { }).logic
          blender
          # Temporarily disabled for: sip-4.19.25 not supported for interpreter python3.12
          # Using stable.blender-hip doesn't work because of: Cannot mix incompatible Qt library (5.15.15) with this library (5.15.14)
          #    cura
          # Taken from https://github.com/nix-community/nur-combined/blob/master/repos/xeals/pkgs/by-name/cu/cura5/package.nix
          #    (pkgs.callPackage ../../pkgs/cura5/package.nix { })
          cura-appimage
          lact
          rustdesk-flutter
          httm # CLI Time Machine (normally only installed via hokage.zfs)
        ];

        # Run each keyboard region command in a shell script, not a multi-line ExecStart.
        systemd.services.g810-led-keyboard = {
          description = "Logitech G213 keyboard LED configuration";
          wantedBy = [ "multi-user.target" ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
          script = ''
            ${pkgs.g810-led}/bin/g213-led -r 1 ff0000
            ${pkgs.g810-led}/bin/g213-led -r 2 ff0000
            ${pkgs.g810-led}/bin/g213-led -r 3 ff0000
            ${pkgs.g810-led}/bin/g213-led -r 4 7fff00
            ${pkgs.g810-led}/bin/g213-led -r 5 7fff00
          '';
        };

        # The keyboard loses its LED configuration during sleep.
        powerManagement.resumeCommands = ''
          ${pkgs.systemd}/bin/systemctl restart g810-led-keyboard.service
        '';

        # Extract

        # https://github.com/NixOS/nixpkgs/issues/215450
        # users.users.${userLogin} = {
        #   packages = with pkgs; [
        #     playwright
        #     (runCommand "wrapped-playwright" { buildInputs = [ makeWrapper ]; } ''
        #     mkdir -p "$out/bin"
        #     makeWrapper "${playwright}/bin/playwright" "$out/bin/playwright" \
        #       --set PLAYWRIGHT_BROWSERS_PATH "${playwright-driver.browsers}"
        #     '')
        #   ];
        # };

        # Try to get get around: /nix/store/lx50avim6rzf20b69q4zwak07c479qwp-udev-rules/60-openocd.rules:188 Unknown group 'plugdev', ignoring.
        # https://github.com/NixOS/nixpkgs/issues/81326#issuecomment-592790668
        users.users.${userLogin} = {
          extraGroups = [ "plugdev" ];
        };

        # Add a normal user for testing purposes
        users.users.test = {
          isNormalUser = true;
        };

        # https://wiki.nixos.org/wiki/steam
        programs.steam = {
          enable = true;
          remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
          dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
        };

        # Try to prevent popping of loudspeakers when audio starts again
        # See https://wiki.nixos.org/wiki/PulseAudio#Disabling_unwanted_modules
        services.pulseaudio.extraConfig = "unload-module module-suspend-on-idle";

        # Increase the console font size for kmscon
        services.kmscon.config."font-size" = 26;

        age.identityPaths = [ "/etc/agenix/host-pq.agekey" ];

        hokage = {
          memory-swap.enable = false;
          tugraz.enable = true;
          synth.enable = true;
          cache.sources = [ "home" ];
          programs.platformio.enable = true;
          nvidia = {
            enable = true;
            # Preserve NVIDIA VRAM across suspend/resume to avoid KWin/Plasma
            # and Electron clients crashing with Xid 13 after wake.
            powerManagement.enable = true;
            packageType = "latest";
            # With kernel 6.17.2 there were no resolutions detected without modesetting
            modesetting.enable = true;
          };
        };
      };
  };
}
