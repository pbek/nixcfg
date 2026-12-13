{
  nixos.hokage.features.system."server-home.nix" =
    {
      config,
      lib,
      ...
    }:
    let
      inherit (config) hokage;
    in
    {
      config = lib.mkIf (hokage.server.variant == "home") {
        # Firewall
        # https://wiki.nixos.org/wiki/Firewall
        networking.firewall = {
          allowedTCPPorts = [ 22 ]; # SSH
        };

        # https://wiki.nixos.org/wiki/Fail2ban
        # Allow local IPs to connect even if they fail to login
        services.fail2ban.ignoreIP = [ "192.168.1.0/16" ];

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

        # Add attic caches
        nix = {
          settings = {
            substituters = [
              "https://nix-cache.qownnotes.org/main"
              "https://nix-cache.qownnotes.org/qownnotes"
            ];
            trusted-public-keys = [
              "main:WYsIaF+ItMNE9Xt976bIGKSKp9jaaVeTzYlfqQqpP28="
              "qownnotes:7hN006Z7xgK5v97WKFo9u3qcVbZIXHtFmPPM3NPERpM="
            ];
          };
        };
      };
    };
}
