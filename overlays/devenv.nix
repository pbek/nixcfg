# devenv's bundled Nix 2.35 still needs libgit2 1.x.
# https://github.com/NixOS/nixpkgs/issues/606560#issuecomment-8065728095
final: prev: {
  devenv = prev.devenv.override {
    nixVersions = prev.nixVersions // {
      nixComponents_git = prev.nixVersions.nixComponents_git.overrideScope (
        _: _: {
          inherit (final) libgit2;
        }
      );
    };
  };
}
