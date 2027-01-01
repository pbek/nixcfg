{ inputs, ... }:
{
  nixos.addons.determinateNix =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.determinate.nixosModules.default ];

      config = lib.mkIf config.determinate.enable {
        # Override the upstream Nix package selected in modules/common.nix.
        nix.package =
          lib.mkForce
            inputs.determinate.inputs.nix.packages.${pkgs.stdenv.hostPlatform.system}.default;
      };
    };
}
