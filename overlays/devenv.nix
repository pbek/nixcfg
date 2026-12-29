# Remove once the nixpkgs pin includes https://github.com/NixOS/nixpkgs/pull/608736.
final: prev: {
  devenv =
    if prev.lib.versionAtLeast prev.libghostty-vt.version "1.0.0" then
      final.callPackage ../pkgs/devenv/package.nix { }
    else
      # Stable still has Ghostty 0.1. Keep the Nix 2.35 workaround there.
      prev.devenv.override {
        nixVersions = prev.nixVersions // {
          nixComponents_git = prev.nixVersions.nixComponents_git.overrideScope (
            _: _: {
              inherit (final) libgit2;
            }
          );
        };
      };
}
