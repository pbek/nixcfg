{ inputs, allOverlays, ... }:
{
  nixos.profiles.common.imports = [
    inputs.home-manager.nixosModules.home-manager
    inputs.catppuccin.nixosModules.catppuccin
    {
      nixpkgs.overlays = allOverlays;
      # Let tools such as Nixbit identify the activated configuration.
      system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
      # Actual theming is handled per user in Hokage.
      catppuccin.autoEnable = false;
    }
    inputs.agenix.nixosModules.age
    ../../hokage
  ];
}
