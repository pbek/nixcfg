{
  nixos.hokage.features.system."catppuccin.nix" =
    {
      config,
      lib,
      inputs,
      ...
    }:
    let
      cfg = config.hokage.catppuccin;
      inherit (config) hokage;
      consolePalette =
        (lib.importJSON "${inputs.catppuccin-palette.outPath}/palette.json").${cfg.flavor}.colors;
    in
    {
      options.hokage.catppuccin = {
        enable = lib.mkEnableOption "Catppuccin theme" // {
          default = true;
        };
        flavor = lib.mkOption {
          type = lib.types.enum [
            "latte"
            "frappe"
            "macchiato"
            "mocha"
          ];
          default = "mocha";
          description = "Catppuccin flavor to use";
        };
      };

      config = lib.mkIf cfg.enable {
        # Bootvine uses ANSI colors on a Linux virtual console, including in the initrd.
        console.colors = lib.mkIf (config.services.bootvine.enable or false) (
          lib.mkDefault (
            map (name: lib.removePrefix "#" consolePalette.${name}.hex) [
              "base"
              "red"
              "green"
              "yellow"
              "blue"
              "mauve"
              "teal"
              "subtext1"
              "surface2"
              "red"
              "green"
              "yellow"
              "blue"
              "pink"
              "teal"
              "text"
            ]
          )
        );

        home-manager.users = lib.genAttrs hokage.usersWithRoot (
          _userName:
          { config, ... }:
          let
            aercTheme = "catppuccin-${config.catppuccin.aerc.flavor}";
            themeAerc = config.catppuccin.enable && config.catppuccin.autoEnable && config.programs.aerc.enable;
            starshipFlavor = config.catppuccin.starship.flavor;
            starshipPalette = "catppuccin_${starshipFlavor}";
            themeStarship =
              config.catppuccin.enable && config.catppuccin.autoEnable && config.programs.starship.enable;
            palette = lib.importJSON "${config.catppuccin.sources.palette}/palette.json";
          in
          {
            imports = [
              inputs.catppuccin.homeModules.catppuccin
            ];

            # https://nix.catppuccin.com/options/main/home/catppuccin/
            catppuccin = {
              enable = true;
              autoEnable = true;
              inherit (cfg) flavor;
              sources.palette = inputs.catppuccin-palette.outPath;
              # The upstream aerc and Starship modules read built themes during evaluation.
              aerc.enable = false;
              starship.enable = false;
              # The pinned integration still writes tui.json, which OpenCode 2 ignores.
              opencode.enable = false;
            };

            home.file."${config.xdg.configHome}/aerc/stylesets/${aercTheme}" = lib.mkIf themeAerc {
              source = "${config.catppuccin.sources.aerc}/${aercTheme}";
            };

            programs.aerc.extraConfig = lib.mkIf themeAerc {
              ui = {
                styleset-name = aercTheme;
                border-char-vertical = "│";
                border-char-horizontal = "─";
              };
            };

            programs.starship.settings = lib.mkIf themeStarship {
              format = lib.mkDefault "$all";
              palette = starshipPalette;
              palettes.${starshipPalette} = lib.mapAttrs (_: color: color.hex) palette.${starshipFlavor}.colors;
            };

            programs.opencode.cli = lib.mkIf config.programs.opencode.enable {
              theme = {
                name =
                  if
                    builtins.elem config.catppuccin.opencode.flavor [
                      "frappe"
                      "macchiato"
                    ]
                  then
                    "catppuccin-${config.catppuccin.opencode.flavor}"
                  else
                    "catppuccin";
                mode = if config.catppuccin.opencode.flavor == "latte" then "light" else "dark";
              };
            };
          }
        );
      };
    };
}
