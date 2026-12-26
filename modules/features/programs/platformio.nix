{
  nixos.hokage.features.programs."platformio.nix" =
    {
      pkgs,
      config,
      lib,
      ...
    }:
    let
      inherit (config) hokage;
      cfg = hokage.programs.platformio;
      # The unstable PlatformIO build uses Flit 4 with Marshmallow 3.
      platformioPkgs = pkgs.stable or pkgs;

      inherit (lib)
        mkEnableOption
        ;
    in
    {
      options.hokage.programs.platformio = {
        enable = mkEnableOption "PlatformIO support";
      };

      config = lib.mkIf cfg.enable {
        environment.systemPackages = with pkgs; [
          platformioPkgs.platformio
          avrdude
        ];

        services.udev.packages = with pkgs; [
          platformioPkgs.platformio-core
          openocd
        ];
      };
    };
}
