{ config, lib, ... }:
let
  common = config.nixos.profiles.common;
  serverProfile = role: {
    inherit (common) specialArgs;
    modules = common.modules ++ [ { hokage.role = lib.mkDefault role; } ];
  };
in
{
  nixos.profiles = {
    serverHome = serverProfile "server-home";
    serverRemote = serverProfile "server-remote";
  };
}
