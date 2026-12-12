{
  nixos.hokage.features.system."desktop.nix" =
    {
      config,
      pkgs,
      lib,
      utils,
      ...
    }:
    let
      inherit (config) hokage;
      inherit (hokage) backtickFirst termFontSize useInternalInfrastructure;
    in
    {
      config = lib.mkIf (hokage.role == "desktop") {
        services.bootvine.enable = lib.mkDefault true;

        # Enable memtest86 based on bootloader
        boot.loader.systemd-boot.memtest86.enable = lib.mkIf config.boot.loader.systemd-boot.enable true;
        boot.loader.grub.memtest86.enable = lib.mkIf config.boot.loader.grub.enable true;

        # Enable CUPS to print documents.
        services.printing.enable = true;
        # Disable avahi to avoid security issues
        # https://discourse.nixos.org/t/cups-cups-filters-and-libppd-security-issues/52780
        services.avahi.enable = false;

        # Allow some insecure packages to be installed
        nixpkgs.config.permittedInsecurePackages = [
          "electron-39.8.10"
          "qtwebkit-5.212.0-alpha4"
        ];

        environment.systemPackages =
          with pkgs;
          let
            requiredPackages = [
            ];
            optionalPackages = lib.optional (!hokage.languages.cplusplus.enable) cmake ++ [
              #    smartgithg
              #    (pkgs.callPackage ../../pkgs/smartgithg/default.nix { })
              #    gittyup
              #    (pkgs.libsForQt5.callPackage ../../pkgs/gittyup/default.nix { })
              kdiff3
              chromium

              loganalyzer
              #    (pkgs.libsForQt5.callPackage ../../pkgs/loganalyzer/default.nix { })
              #    noseyparker
              #    (pkgs.callPackage ../../pkgs/noseyparker/default.nix { })

              # (pkgs.callPackage ../../pkgs/proton-authenticator/package.nix { })
              proton-authenticator

              # (pkgs.callPackage ../../pkgs/nixbit/package.nix { })

              keepassxc
              gcc
              gdb
              kwi # GPU-accelerated KDE terminal
              chromium
              google-chrome
              (vscode-with-extensions.override {
                vscodeExtensions = with vscode-extensions; [
                  github.copilot
                  github.copilot-chat
                ];
              })
              yubikey-manager
              pam_u2f
              yubico-pam
              #    scdaemon
              #    pcscd
              exfatprogs
              f2fs-tools
              ferdium
              wireguard-tools
              nixpkgs-review
              nix-search-cli

              #    pinentry-curses
              pinentry-qt # For some reason this wasn't installed by the gpg settings
              euro-office-desktopeditors
              github-copilot-cli
              smartmontools
              lazydocker
              nil # Nix language server for kate
              # marksman # Markdown language server for kate
              act # Run GitHub Actions locally
              # (callPackage ../../pkgs/zen-browser/package.nix {})
              tokstat
              sonar # Inspect and manage services listening on localhost ports
              lan-orangutan # Self-hosted network discovery tool
              ziggity # Git TUI client
              gocryptfs # Encrypted filesystem in userspace, used by KDE Vault

              aspell # Dictionaries for QOwnNotes
              aspellDicts.en
              aspellDicts.de

              lurk # strace "replacement"

              # (pkgs.callPackage ../../pkgs/qmd/package.nix { })

              signal-desktop
              kdePackages.neochat
              # telegram-desktop
              # whatsapp-electron

              harper # Grammar checker
              rumdl # Markdown linter and formatter

              # codexbar-cli # AI provider usage stats CLI

              # handy # TTS system tray app
              glab # GitLab CLI tool
            ];
          in
          requiredPackages
          ++ lib.optionals useInternalInfrastructure [
            kanboard-cli
            bitwarden-cli
          ]
          ++ utils.removePackagesByName optionalPackages hokage.excludePackages;

        programs.fish = {
          shellAliases = {
            lzd = "lazydocker";
          };

          shellAbbrs = {
            strace = "lurk";
          };
        };

        # Docker
        # https://wiki.nixos.org/wiki/Docker
        virtualisation.docker.enable = true;
        # Disable logging on desktop to prevent disk space issues and spamming the journal (but this causes no logging at all!)
        # https://docs.docker.com/engine/logging/configure/
        # Note: Doesn't seem to do anything
        #  virtualisation.docker.logDriver = "none";

        services.pcscd.enable = true;
        services.udev.packages = [ pkgs.yubikey-personalization ];
        #  programs.ssh.startAgent = false;

        # Enable resoved to let wireguard set a DNS
        services.resolved.enable = true;

        # https://github.com/Aetf/kmscon
        fonts.packages = [ pkgs.source-code-pro ];

        services.kmscon = {
          enable = lib.mkDefault true;
          config."font-name" = "Source Code Pro";
          # https://github.com/Aetf/kmscon/blob/develop/src/kmscon_conf.c
          extraOptions = "--xkb-layout ${if backtickFirst then "de-backtick" else "de"}";
        };

        # kmscon's NixOS module unconditionally wires kmsconvt@tty1 into getty.target,
        # which causes it to hold /dev/dri/card* exclusively and prevents kwin_wayland
        # (started by plasmalogin on VT1) from opening the DRM device.
        # Move kmscon to VT2 so VT1 is free for the display manager.
        systemd.services."kmsconvt@tty1".wantedBy = lib.mkForce [ ];
        systemd.services."kmsconvt@tty2".wantedBy = [ "getty.target" ];

        # https://rycee.gitlab.io/home-manager/options.html
        # https://nix-community.github.io/home-manager/options.html#opt-home.file
        home-manager.users = lib.genAttrs hokage.users (_userName: {
          programs = {
            gh = {
              enable = true;
              extensions = [ pkgs.gh-stack ];
            };

            # Terminal with OSC 52 support
            kitty = {
              enable = true;
              font = {
                name = "FiraCode Nerd Font";
                size = termFontSize;
              };
              shellIntegration = {
                enableFishIntegration = true;
                enableBashIntegration = true;
              };
            };
            mcp = {
              enable = true;
              servers = {
                # https://github.com/akirak/nix-playwright-mcp/
                nix-playwright = {
                  command = "nix";
                  args = [
                    "run"
                    "github:akirak/nix-playwright-mcp"
                  ];
                };
              };
            };

            # Enable https://wezfurlong.org/wezterm/ for terminal with OSC 52 support for zellij clipboard via SSH
            #      wezterm = {
            #        enable = true;
            #        # https://wezfurlong.org/wezterm/config/lua/wezterm/font.html?h=font
            #        extraConfig = ''
            #          return {
            #            animation_fps = 1,
            #            cursor_blink_rate = 0,
            #            font = wezterm.font(
            #              'FiraCode Nerd Font',
            #              { weight = 'Medium' }
            #            ),
            #            font_size = ${toString termFontSize},
            #            color_scheme = 'Breeze (Gogh)',
            #            use_fancy_tab_bar = false,
            #            tab_max_width = 32,
            #            hide_tab_bar_if_only_one_tab = false,
            #            keys = {
            #              { key = 'LeftArrow', mods = 'SHIFT', action = wezterm.action.ActivateTabRelative(-1) },
            #              { key = 'RightArrow', mods = 'SHIFT', action = wezterm.action.ActivateTabRelative(1) },
            #            },
            #          }
            #        '';
            #      };
          };
        });
      };
    };
}
