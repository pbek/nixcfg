# Backport the CLI update from https://github.com/NixOS/nixpkgs/pull/603606.
final: prev:
let
  version = "2.6.3";
  backport = prev.opencode.overrideAttrs (
    finalAttrs: prevAttrs: {
      inherit version;

      src = final.fetchFromGitHub {
        owner = "anomalyco";
        repo = "opencode";
        tag = "v${version}";
        hash = "sha256-YgV1j2zzdBMI3id1HE93jSPp1900LV1Yur/bhXZC2hE=";
      };

      bunDeps = prevAttrs.bunDeps.overrideAttrs {
        inherit (finalAttrs) src version;
        outputHash = "sha256-7kLQ0Jzj/itC3SIMnw899GAYEfnXFN37RNgq3cadj7g=";
      };

      # The old Electron desktop and bundled web app workspaces are gone.
      configurePhase =
        builtins.replaceStrings
          [ "  --filter './packages/app' \\\n" "  --filter './packages/desktop' \\\n" ]
          [ "" "" ]
          prevAttrs.configurePhase;
      buildPhase =
        builtins.replaceStrings [ "--skip-ripgrep" ] [ "--skip-ripgrep --skip-web-ui" ]
          prevAttrs.buildPhase;
    }
  );
in
{
  opencode =
    if prev.lib.versionAtLeast prev.opencode.version version then prev.opencode else backport;
}
