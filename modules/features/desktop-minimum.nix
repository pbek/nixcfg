{
  nixos.hokage.features.system."desktop-minimum.nix" =
    {
      lib,
      config,
      pkgs,
      inputs,
      utils,
      ...
    }:
    let
      inherit (config) hokage;
      inherit (hokage) userLogin;
      inherit (hokage) useSharedKey;
      inherit (hokage) useSecrets;

      inherit (lib)
        mkIf
        ;
    in
    {
      config = mkIf (hokage.role == "desktop" || hokage.role == "ally") {
        boot.kernel.sysctl = {
          # Note that inotify watches consume 1kB on 64-bit machines.
          "fs.inotify.max_user_watches" = 1048576; # default: 8192
          "fs.inotify.max_user_instances" = 1024; # default: 128
          "fs.inotify.max_queued_events" = 32768; # default: 16384
        };

        # Enable the X11 windowing system.
        services.xserver.enable = true;

        # Prefer Xorg's shared documentation when both X servers are installed.
        programs.xwayland.package = lib.mkIf config.services.xserver.enable (
          lib.mkDefault (
            lib.lowPrio (pkgs.xwayland.override { inherit (config.programs.xwayland) defaultFontPath; })
          )
        );

        # Enable the KDE Plasma Desktop Environment.
        # https://wiki.nixos.org/wiki/KDE
        services.displayManager.sddm.enable = lib.mkDefault true;
        programs.kdeconnect.enable = true;

        # Try to fix favorite menu reloading
        # https://github.com/NixOS/nixpkgs/issues/414909#issuecomment-3216038215
        system.userActivationScripts = {
          "restart-plasma" = ''
            ${pkgs.xdg-utils}/bin/xdg-desktop-menu forceupdate
          '';
        };

        # Enable bluetooth
        hardware.bluetooth.enable = true;

        # Firewall
        # https://wiki.nixos.org/wiki/Firewall
        networking.firewall = {
          enable = true;
          allowedTCPPortRanges = [
            {
              from = 1714;
              to = 1764;
            } # KDE Connect
          ];
          allowedTCPPorts = [ 22 ]; # SSH
          allowedUDPPortRanges = [
            {
              from = 1714;
              to = 1764;
            } # KDE Connect
          ];
        };

        # Configure keymap in X11
        services.xserver.xkb = {
          layout = lib.mkDefault (if hokage.backtickFirst then "de-backtick" else "de");
          variant = lib.mkDefault (if hokage.backtickFirst then "" else "nodeadkeys");
          extraLayouts = lib.mkIf hokage.backtickFirst {
            de-backtick = {
              description = "German (backtick first)";
              languages = [ "deu" ];
              symbolsFile = pkgs.writeText "de-backtick" ''
                default partial alphanumeric_keys
                xkb_symbols "basic" {
                  include "de(nodeadkeys)"
                  key <AE12> { [ grave, acute, cedilla, ogonek ] };
                };
              '';
            };
          };
        };

        # Enable touchpad support (enabled default in most desktopManager).
        # services.xserver.libinput.enable = true;

        # Allow unfree packages
        nixpkgs.config.allowUnfree = true;

        nix = {
          settings = {
            substituters = [
              "https://nix-community.cachix.org"
              "https://nix-cache.qownnotes.org/main"
              "https://nix-cache.qownnotes.org/qownnotes"
            ];
            trusted-public-keys = [
              "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
              "main:WYsIaF+ItMNE9Xt976bIGKSKp9jaaVeTzYlfqQqpP28="
              "qownnotes:7hN006Z7xgK5v97WKFo9u3qcVbZIXHtFmPPM3NPERpM="
            ];
          };
        };

        # https://wiki.nixos.org/wiki/Fonts
        # fonts for starship
        fonts.packages = with pkgs; [
          fira-code
          fira-code-symbols
          fira-sans
          nerd-fonts.fira-code
          nerd-fonts.droid-sans-mono
        ];

        environment.systemPackages =
          with pkgs;
          let
            requiredPackages = [
            ];
            optionalPackages = [
              attic-client
              inputs.agenix.packages.x86_64-linux.default
              magic-wormhole
              xclip
              fishPlugins.fzf-fish
              usbutils # lsusb

              # qc
              (pkgs.callPackage ../../pkgs/qc/default.nix { })
              bluez
              nextcloud-client
            ];
          in
          requiredPackages ++ utils.removePackagesByName optionalPackages hokage.excludePackages;

        programs.firefox.enable = !builtins.elem "firefox" hokage.excludePackages;

        # Some programs need SUID wrappers, can be configured further or are
        # started in user sessions.
        programs.mtr.enable = true;
        programs.gnupg.agent = {
          enable = true;
          enableSSHSupport = true;
          # You seem to need to set the default pinentry, otherwise there is a conflict
          # Try to use pinentry-qt to be able to enter the password in kmail
          pinentryPackage = pkgs.pinentry-qt;
        };

        # Enable Fwupd
        # https://wiki.nixos.org/wiki/Fwupd
        services.fwupd.enable = true;

        # Enable Netbird Wireguard VPN service
        services.netbird.enable = true;

        users.users = lib.genAttrs hokage.users (
          _userName:
          mkIf useSharedKey {
            openssh.authorizedKeys.keyFiles = lib.optionals (!lib.hasPrefix "dp" config.networking.hostName) [
              ../hokage/ssh-admin-pq.pub
              ../hokage/ssh-admin-pq-rsa-replacement.pub
            ];
            openssh.authorizedKeys.keys = [
              # Yubikey public key
              "sk-ecdsa-sha2-nistp256@openssh.com AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBFDWxqigrXdCx7mX/yvBpHJf2JIab9HIrjof+sCbn0cOr/NySAirjE7tWxkZJPBrUs/8wSgn/rFO742O+NkOXTYAAAAEc3NoOg== omega@yubikey"
            ];
          }
        );

        # https://rycee.gitlab.io/home-manager/options.html
        # https://nix-community.github.io/home-manager/options.html#opt-home.file
        home-manager.users = lib.genAttrs hokage.users (_userName: {
          # Set some fish shell aliases
          programs.fish.shellAliases = {
            qce = "qc exec --command --color --atuin";
            qcel = "qc exec --command --color --atuin --last";
            qcs = "qc search --color";
            qcsw = "qc switch";
            pwdc = "pwd | xclip -sel clip";
            fwup = "fwupdmgr get-updates";
          };

          # allow unfree packages in nix-shell
          home.file.".config/nixpkgs/config.nix".text = ''
            {
              allowUnfree = true;
            }
          '';

          # Set up "shells" directory (e.g. for JetBrains IDEs and QtCreator)
          home.file.".shells" = {
            source = ../../files/shells;
          };

          # KDE Plasma 5
          home.file.".local/share/kservices5" = {
            source = ../../files/kservices5;
          };

          # KDE Plasma 6
          home.file.".local/share/kio/servicemenus" = {
            source = ../../files/kservices5;
          };

          # Add config for zellij
          home.file.".config/zellij" = {
            source = ../../files/zellij;
          };

          # Add color schema for konsole
          home.file.".local/share/konsole/Catppuccin-Mocha-pbek.colorscheme" = {
            source = ../../files/konsole/Catppuccin-Mocha-pbek.colorscheme;
          };
        });

        # Disable wakeup from USB devices
        powerManagement.powerDownCommands = ''
          for f in /sys/bus/usb/devices/*/power/wakeup
          do
            echo "disabled" > $f
          done
        '';

        # https://github.com/NixOS/nixpkgs/pull/66480/files
        programs.fuse.userAllowOther = true;

        # KDE partition-manager doesn't work when installed directly
        programs.partition-manager.enable = true;

        # List services that you want to enable:

        # Open ports in the firewall.
        # networking.firewall.allowedTCPPorts = [ ... ];
        # networking.firewall.allowedUDPPorts = [ ... ];
        # Or disable the firewall altogether.
        # networking.firewall.enable = false;

        age.secrets =
          if useSecrets then
            {
              # Add nixpkgs-review environment
              nixpkgs-review = {
                file = ../../secrets/nixpkgs-review.age;
                path = "/home/${userLogin}/.secrets/nixpkgs-review.env";
                owner = userLogin;
                group = "users";
                mode = "600";
              };

              pia-user = {
                file = ../../secrets/pia-user.age;
                path = "/home/${userLogin}/.secrets/pia-user";
                owner = userLogin;
                group = "users";
                mode = "600";
              };

              pia-pass = {
                file = ../../secrets/pia-pass.age;
                path = "/home/${userLogin}/.secrets/pia-pass";
                owner = userLogin;
                group = "users";
                mode = "600";
              };

              github-token = {
                file = ../../secrets/github-token.age;
                path = "/home/${userLogin}/.secrets/github-token";
                owner = userLogin;
                group = "users";
                mode = "600";
              };

              neosay = {
                file = ../../secrets/neosay.age;
                path = "/home/${userLogin}/.config/neosay/config.json";
                owner = userLogin;
                group = "users";
                mode = "600";
              };

              atuin = {
                file = ../../secrets/atuin.age;
                path = "/home/${userLogin}/.secrets/atuin-key";
                owner = userLogin;
                group = "users";
                mode = "600";
              };

              qc-config = {
                file = ../../secrets/qc-config.age;
                path = "/home/${userLogin}/.config/qc/config.toml";
                owner = userLogin;
                group = "users";
                mode = "600";
              };
            }
          else
            { };
      };
    };
}
