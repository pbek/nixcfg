{
  nixos.hokage.features.system."rog-ally.nix" =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      inherit (config) hokage;
      inherit (hokage) userLogin;

      edenLauncher = pkgs.writeShellScript "eden-ally" ''
        configDir="''${XDG_CONFIG_HOME:-$HOME/.config}/eden"
        configFile="$configDir/qt-config.ini"

        # Seed the controller shortcut only before Eden creates a profile.
        if [[ ! -e "$configFile" && ! -L "$configFile" ]] &&
          ${pkgs.coreutils}/bin/mkdir -p -- "$configDir" &&
          defaults=$(${pkgs.coreutils}/bin/mktemp -- "$configDir/.qt-config.XXXXXX"); then
          if ${pkgs.coreutils}/bin/cat > "$defaults" <<'EOF'
        [UI]
        Shortcuts\Main%20Window\Exit%20Eden\Controller_KeySeq=L+R+Minus
        Shortcuts\Main%20Window\Exit%20Eden\Controller_KeySeq\default=false
        EOF
          then
            ${pkgs.coreutils}/bin/ln -T -- "$defaults" "$configFile" 2>/dev/null || true
          fi
          ${pkgs.coreutils}/bin/rm -f -- "$defaults"
        fi

        exec ${lib.getExe pkgs.eden} "$@"
      '';

      edenAlly = pkgs.symlinkJoin {
        name = "eden-ally-${pkgs.eden.version}";
        paths = [ pkgs.eden ];
        inherit (pkgs.eden) meta;
        postBuild = ''
          ln -sfn ${edenLauncher} "$out/bin/eden"
        '';
      };
    in
    {
      config = lib.mkIf (hokage.role == "ally") {
        networking = {
          networkmanager.enable = true;
        };

        # You need to set `maliit` in the Virtual Keyboard settings in the System Settings to use the virtual keyboard
        # And in the lock screen, you need to click the "Enter" button once so the virtual keyboard appears
        # See https://github.com/NixOS/nixpkgs/issues/303526#issuecomment-2692831998
        services.desktopManager.plasma6.enable = true;
        environment.plasma6.excludePackages = [ pkgs.kdePackages.spectacle ]; # Use the OCR-enabled build below.
        services.displayManager.defaultSession = "plasma";
        services.displayManager.plasma-login-manager.enable = true;
        services.displayManager.sddm.enable = false;

        # GTK themes are not applied in Wayland applications / Window Decorations missing / Cursor looks different
        # https://wiki.nixos.org/wiki/KDE#GTK_themes_are_not_applied_in_Wayland_applications_.2F_Window_Decorations_missing_.2F_Cursor_looks_different
        programs.dconf.enable = true;

        # Don't do a nix gc when we want to play games
        programs.nh.clean.enable = false;

        #    environment.sessionVariables = {
        #      # Try to fix ryubing freezing issues by disabling the open-source AMD graphics driver, which is not well supported on the ROG Ally's hardware
        #      # RADV_DEBUG = "nogpl";
        #      # Try to fix ryubing freezing issues by forcing the use of the X11 backend instead of Wayland, which has better compatibility with some games and applications
        #      AVALONIA_BACKEND = "x11";
        #    };
        #
        #    # Try to fix ryubing freezing issues by enabling OpenGL support, which is required for hardware acceleration and better performance in games and applications
        #    hardware.graphics = {
        #      enable = true;
        #      enable32Bit = true; # Important for Switch emulation
        #    };

        #  environment.systemPackages = with pkgs.kdePackages; [
        environment.systemPackages = with pkgs; [
          kdePackages.kwalletmanager
          kdePackages.plasma-systemmonitor
          (kdePackages.spectacle.override {
            tesseractLanguages = [
              "eng"
              "deu"
            ];
          })
          kdePackages.ark
          kdePackages.bluedevil
          kdePackages.dolphin
          kdePackages.dolphin-plugins
          kdePackages.gwenview
          kdePackages.koko
          kdePackages.okular
          kdePackages.plasma-browser-integration
          kdePackages.plasma-disks
          kdePackages.plasma-nm
          kdePackages.plasma-pa
          kdePackages.kate
          kdePackages.plasma-keyboard

          onboard # On-screen keyboard
          google-chrome # Touch scrolling in Chrome
          #    heroic-unwrapped # Epic Games Store
          lutris-unwrapped # Game manager
          edenAlly # Nintendo Switch emulator
          ferdium
          qc
          #    (pkgs.callPackage ../../pkgs/qc/default.nix { })
          nextcloud-client
          qjoypad # Joystick mapper
          maliit-keyboard # Virtual keyboard
        ];

        # Touch screen gestures
        services.touchegg.enable = true;

        #  # In addition to audio.nix we want to enable low-latency audio
        #  # https://github.com/fufexan/nix-gaming?tab=readme-ov-file#pipewire-low-latency
        #  services.pipewire = {
        #    lowLatency = {
        #      # enable this module
        #      enable = true;
        #      # defaults (no need to be set unless modified)
        #      quantum = 64;
        #      rate = 48000;
        #    };
        #  };

        # https://wiki.nixos.org/wiki/PipeWire#Low-latency_setup
        services.pipewire.extraConfig.pipewire."92-low-latency" = {
          context.properties = {
            default.clock.rate = 48000;
            default.clock.quantum = 32;
            default.clock.min-quantum = 32;
            default.clock.max-quantum = 32;
          };
        };

        # Enable asusctl daemon.
        services.asusd.enable = lib.mkDefault true;

        services.handheld-daemon = {
          enable = true;
          user = userLogin;
          ui.enable = true;
          # Match upstream's Python distribution name for the metadata check.
          package = pkgs.handheld-daemon.overridePythonAttrs (_: {
            pname = "hhd";
          });
        };

        # Enable Tailscale VPN
        # Use `sudo tailscale up --accept-routes` to connect to the VPN
        services.tailscale.enable = true;

        hokage = {
          # Turn off default graphical system, we want to use our own configuration
          useGraphicalSystem = false;
          termFontSize = 15.0;
          gaming.enable = true;
          cache.sources = [ "home" ];
          useSecrets = false;
          zfs.enable = true;
        };
      };
    };
}
