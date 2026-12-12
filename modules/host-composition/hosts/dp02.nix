{ config, ... }:
{
  # TU ThinkBook Manuel
  nixos.hosts.dp02 = {
    directory = ../../../hosts/dp02;
    profile = config.nixos.profiles.desktop;
  };
}
