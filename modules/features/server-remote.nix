{
  nixos.hokage.features.system."server-remote.nix" =
    {
      config,
      lib,
      ...
    }:
    let
      inherit (config) hokage;
    in
    {
      config = lib.mkIf (hokage.server.variant == "remote") {
        # Enable QEMU guest services (qemu-guest-agent) for Netcup
        services.qemuGuest.enable = true;

        # https://mynixos.com/options/services.openssh
        services.openssh = {
          listenAddresses = [
            {
              addr = "0.0.0.0";
              port = 2222;
            }
          ];
        };

        # Firewall
        # https://wiki.nixos.org/wiki/Firewall
        networking.firewall = {
          allowedTCPPorts = [ 2222 ]; # SSH
        };

        users.users = lib.genAttrs hokage.users (_userName: {
          openssh.authorizedKeys.keyFiles = lib.optionals (!lib.hasPrefix "dp" config.networking.hostName) [
            ../hokage/ssh-admin-pq.pub
            ../hokage/ssh-admin-pq-rsa-replacement.pub
          ];
          openssh.authorizedKeys.keys = [
            # Yubikey public key
            "sk-ecdsa-sha2-nistp256@openssh.com AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBFDWxqigrXdCx7mX/yvBpHJf2JIab9HIrjof+sCbn0cOr/NySAirjE7tWxkZJPBrUs/8wSgn/rFO742O+NkOXTYAAAAEc3NoOg== omega@yubikey"
          ];
        });
      };
    };
}
