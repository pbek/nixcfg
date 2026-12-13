{ config, lib, ... }:
let
  common = config.nixos.profiles.common;
  serverProfile = variant: {
    inherit (common) specialArgs;
    modules = common.modules ++ [
      {
        hokage = {
          role = lib.mkDefault "server-${variant}";
          server.variant = lib.mkDefault variant;
        };
      }
    ];
  };
in
{
  nixos.profiles = {
    serverHome = serverProfile "home";
    serverRemote = serverProfile "remote";
  };
}
