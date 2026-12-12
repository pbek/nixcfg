{ config, ... }:
let
  homeModule = config.homeManager.features.openssh;
in
{
  homeManager.features.openssh = {
    # Add the YubiKey public SSH key.
    home.file.".ssh/id_ecdsa_sk.pub".text = ''
      sk-ecdsa-sha2-nistp256@openssh.com AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBFDWxqigrXdCx7mX/yvBpHJf2JIab9HIrjof+sCbn0cOr/NySAirjE7tWxkZJPBrUs/8wSgn/rFO742O+NkOXTYAAAAEc3NoOg== yubikey@secret
    '';
  };

  nixos.hokage.features.programs."openssh.nix" =
    {
      lib,
      config,
      ...
    }:
    let
      inherit (config) hokage;
      inherit (hokage) userLogin;
      inherit (hokage) useSecrets;
      inherit (hokage) useSharedKey;
    in
    {
      config = lib.mkIf (hokage.role == "desktop" || hokage.role == "ally") {
        # https://mynixos.com/options/services.openssh
        services.openssh = {
          enable = true;
          openFirewall = lib.mkForce true;

          settings.X11Forwarding = true;
          settings.PasswordAuthentication = false;
          settings.KbdInteractiveAuthentication = false;
          settings.PermitRootLogin = lib.mkForce "no";

          # To use with nixos-anywhere you need to use this settings
          #    settings.PermitRootLogin = "yes";
          #    settings.PasswordAuthentication = true;

          extraConfig = "StreamLocalBindUnlink yes";
        };

        home-manager.users = lib.genAttrs hokage.users (_: lib.mkIf useSharedKey homeModule);

        # Add Yubikey private ssh key
        age.secrets =
          if useSecrets then
            {
              id_ecdsa_sk = {
                file = ../../../secrets/id_ecdsa_sk.age;
                path = "/home/${userLogin}/.ssh/id_ecdsa_sk";
                owner = userLogin;
                group = "users";
                mode = "600";
              };
            }
          else
            { };
      };
    };
}
