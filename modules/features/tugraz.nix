{
  nixos.hokage.features.system."tugraz.nix" =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      inherit (config) hokage;
      cfg = hokage.tugraz;
    in
    {
      options.hokage.tugraz = {
        enable = lib.mkEnableOption "TU Graz infrastructure" // {
          default = cfg.enableExternal;
        };
        enableOrca = lib.mkEnableOption "Orca screen reader support" // {
          default = cfg.enableExternal;
        };
        enableExternal = lib.mkEnableOption "settings for externally managed desktop";
      };

      config = lib.mkIf (cfg.enable || cfg.enableExternal) {
        environment.systemPackages =
          with pkgs;
          [
            go-passbolt-cli
            kanboard-cli
            # (pkgs.callPackage ../../pkgs/go-passbolt-cli/default.nix { })
            wstunnel # WebSocket tunnel for accessing local development environments
            glab # GitLab CLI tool
          ]
          ++ lib.optionals cfg.enableExternal [
            zulip
          ];

        # Add the openconnect plugin for NetworkManager
        networking.networkmanager.plugins = with pkgs; [
          networkmanager-openconnect
        ];

        # xdebug
        networking.firewall.allowedTCPPorts = [
          9000
          9003
          8888 # For the wstunnel websocket tunnel
        ];

        # Screen reader for visually impaired users
        services.orca.enable = cfg.enableOrca;
        # Fix for orca not working: The name org.a11y.Bus was not provided by any .service files
        services.gnome.at-spi2-core.enable = cfg.enableOrca;

        # https://home-manager-options.extranix.com
        home-manager.users = lib.genAttrs hokage.users (_userName: {
          programs = {
            fish = {
              shellAliases = {
                # Shell alias to update the system and home-manager configuration
                nixos-update = "cd ~/nixcfg || ~/Code/nixcfg || cd /etc/nixos && git pull && just switch";
              };
              shellAbbrs = {
                update-nixos = "nixos-update";
              };
            };
            # https://searchix.alanpearce.eu/options/home-manager/search?query=git
            git = {
              settings = {
                url = {
                  "ssh://git@gitlab.tugraz.at/" = {
                    insteadOf = "https://gitlab.tugraz.at/";
                  };
                };
                pull = {
                  rebase = true;
                };
                rebase = {
                  autoStash = true;
                };
                blame = {
                  ignoreRevsFile = ".git-blame-ignore-revs";
                };
              };
            };
            opencode.skills.tugraz-kanboard = ../hokage/skills/tugraz-kanboard/SKILL.md;
          };
        });

        # Add common settings when externally managed
        hokage = {
          useInternalInfrastructure = lib.mkIf cfg.enableExternal (lib.mkDefault false);
          useSecrets = lib.mkIf cfg.enableExternal (lib.mkDefault false);
          useSharedKey = lib.mkIf cfg.enableExternal (lib.mkDefault false);
          programs.atuin.enable = lib.mkIf cfg.enableExternal (lib.mkDefault false);
          programs.espanso.enable = lib.mkIf cfg.enableExternal (lib.mkDefault false);
          languages.javascript.enable = lib.mkIf cfg.enableExternal (lib.mkDefault true);
          languages.php.enable = lib.mkIf cfg.enableExternal (lib.mkDefault true);
        };
      };
    };
}
