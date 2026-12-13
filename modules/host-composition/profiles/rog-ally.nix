{ config, lib, ... }:
let
  desktop = config.nixos.profiles.desktop;
in
{
  nixos.profiles.rogAlly = {
    inherit (desktop) specialArgs;
    modules = desktop.modules ++ [ { hokage.role = lib.mkDefault "ally"; } ];
  };
}
