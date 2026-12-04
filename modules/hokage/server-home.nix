{
  config,
  lib,
  ...
}:
let
  inherit (config) hokage;
in
{
  config = lib.mkIf (hokage.role == "server-home") {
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
        ./ssh-admin-pq.pub
        ./ssh-admin-pq-rsa-replacement.pub
      ];
      openssh.authorizedKeys.keys = [
        # Yubikey public key
        "sk-ecdsa-sha2-nistp256@openssh.com AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBFDWxqigrXdCx7mX/yvBpHJf2JIab9HIrjof+sCbn0cOr/NySAirjE7tWxkZJPBrUs/8wSgn/rFO742O+NkOXTYAAAAEc3NoOg== omega@yubikey"
        # Legacy RSA public key
        "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDYsC+RPXB97SWZwKfeVTAyBjnyyFeoJoioVdyX1TwLQWRX/1RQdEfvT7dG8VEE5R141U5Xig6EFZ0r9wxvJhdyJcrlSasDWK8SEwxUmwi++YU8+63cruV4/3lSmBSoVT++HnDI9LAx8a4IudO4FMYS2f2VWXe22e2mmuFmm46JvLSTQp02yJo19EGiQXoQgnRjqcLGk50QY9S04xRZNML84+iDCO061gCxIqw2y+wSW3nJOJIuNhgTYTCKKBXYS/6W220EKe5IP+l2VpIW02RInNEPwT/HY2Who/XLtAu0weLO7n+P4M+LUWhRJGju994pYpNLd8kawVRdSBWp6rl9 omega@tuvb"
        # Semaphore public key
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGzO+EWuGkod47PvcI+ncJ11LTOMdlI4huXE4EWEaVoT omega@semaphore"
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
}
