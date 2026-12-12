{ config, ... }:
let
  homeModule = config.homeManager.features.trippy;
in
{
  homeManager.features.trippy = { pkgs, ... }: {
    programs.trippy = {
      enable = true;
      package = pkgs.trippy;
      # https://trippy.rs/reference/theme/
      settings.theme-colors.bg-color = "000000";
    };
  };

  nixos.hokage.features.programs."trippy.nix" =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config) hokage;
    in
    {
      options.hokage.programs.trippy.enable = lib.mkEnableOption "Trippy configuration" // {
        default = true;
      };

      config = lib.mkIf hokage.programs.trippy.enable {
        programs.fish.shellAbbrs = {
          traceroute = "trip";
          mtr = "trip";
        };

        # https://trippy.rs/guides/privileges/#linux-only-set-capabilities
        security.wrappers.trip = {
          owner = "root";
          group = "root";
          capabilities = "cap_net_raw+p";
          source = "${pkgs.trippy}/bin/trip";
        };

        # Use the same package as the NixOS wrapper, even with separate Home Manager pkgs.
        home-manager.users = lib.genAttrs hokage.usersWithRoot (_: homeModule { inherit pkgs; });
      };
    };
}
