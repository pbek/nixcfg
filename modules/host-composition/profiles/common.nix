{
  config,
  inputs,
  allOverlays,
  ...
}:
{
  nixos.profiles.common.modules = [
    inputs.home-manager.nixosModules.home-manager
    inputs.catppuccin.nixosModules.catppuccin
    (
      { pkgs, ... }:
      {
        nixpkgs.overlays = allOverlays;
        # Use stable until the upstream man-page installation is fixed.
        programs.television.package = pkgs.stable.television;
        # Let tools such as Nixbit identify the activated configuration.
        system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
        # Actual theming is handled per user in Hokage.
        catppuccin.autoEnable = false;
      }
    )
    inputs.agenix.nixosModules.age
    (import ../../hokage/lib/module.nix {
      featureModules = config.nixos.hokage.features;
    })
  ];
}
