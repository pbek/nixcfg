{
  nixos.hokage.features.system."nixhostforge.nix" =
    {
      config,
      inputs,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.hokage.services.nixhostforge;
      retainedBuilds = "${config.services.nixhostforge.stateDir}/retained-builds";
      nixWithRetention = pkgs.writeShellScriptBin "nix" ''
        if [[ $# -gt 0 && " $* " == *" build "* ]]; then
          case "''${!#}" in
            .#nixosConfigurations.*.config.system.build.toplevel)
              # Nix registers each out-link as an indirect GC root. Forge's
              # shared default result link only protects the most recent build.
              buildDir=$(${pkgs.coreutils}/bin/mktemp -d "${retainedBuilds}/build.XXXXXXXXXX") || exit 1
              trap '${pkgs.coreutils}/bin/rmdir "$buildDir" 2>/dev/null || true' EXIT
              ${pkgs.nix}/bin/nix "$@" --out-link "$buildDir/result"
              exit $?
              ;;
          esac
        fi
        exec ${pkgs.nix}/bin/nix "$@"
      '';
    in
    {
      imports = [
        inputs.nixhostforge.nixosModules.default
      ];

      options.hokage.services.nixhostforge = {
        enable = lib.mkEnableOption "NixHostForge host configuration prebuilder";

        repository = lib.mkOption {
          type = lib.types.str;
          default = "https://github.com/pbek/nixcfg.git";
          description = "Git repository URL containing the Nix flake to check.";
        };

        branch = lib.mkOption {
          type = lib.types.str;
          default = "main";
          description = "Git branch to watch.";
        };

        interval = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          example = "15m";
          description = "Polling interval as a Go duration string. Leave null to configure it in the web UI.";
        };

        listenAddress = lib.mkOption {
          type = lib.types.str;
          default = "0.0.0.0";
          description = "Address for the web interface to listen on.";
        };

        port = lib.mkOption {
          type = lib.types.port;
          default = 9637;
          description = "Port for the web interface.";
        };

        openFirewall = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Open the web interface port in the firewall.";
        };

        concurrency = lib.mkOption {
          type = lib.types.nullOr lib.types.ints.positive;
          default = null;
          example = 1;
          description = "Maximum number of concurrent host builds. Leave null to configure it in the web UI.";
        };

        retentionDays = lib.mkOption {
          type = lib.types.nullOr lib.types.ints.positive;
          default = null;
          example = 14;
          description = "Minimum days to keep each successful host build rooted in the local Nix store.";
        };
      };

      config = lib.mkIf cfg.enable {
        services.nixhostforge = {
          inherit (cfg)
            repository
            branch
            interval
            listenAddress
            port
            openFirewall
            concurrency
            ;

          enable = true;
        };

        systemd = lib.mkIf (cfg.retentionDays != null) {
          tmpfiles.rules = [ "d ${retainedBuilds} 0750 nixhostforge nixhostforge -" ];
          services.nixhostforge.path = lib.mkBefore [ nixWithRetention ];
          services.nixhostforge-expire-builds = {
            description = "Expire old NixHostForge build roots";
            startAt = "daily";
            serviceConfig = {
              Type = "oneshot";
              User = "nixhostforge";
              Group = "nixhostforge";
            };
            script =
              let
                retentionMinutes = toString (cfg.retentionDays * 24 * 60);
              in
              ''
                ${pkgs.findutils}/bin/find "${retainedBuilds}" -mindepth 2 -maxdepth 2 \
                  -type l -name result -mmin +${retentionMinutes} -delete
                ${pkgs.findutils}/bin/find "${retainedBuilds}" -mindepth 1 -maxdepth 1 \
                  -type d -name 'build.*' -empty -mmin +${retentionMinutes} -delete
              '';
          };
        };
      };
    };
}
