# Backport https://github.com/NixOS/nixpkgs/pull/597221 and
# https://github.com/NixOS/nixpkgs/pull/597283 without changing the kernel or its toolchain.
# Remove once the locked nixpkgs ships ZFS 2.4.5 or newer.
final: prev:
let
  bump =
    pkg:
    if pkg.version == "2.4.4" then
      pkg.override (original: {
        # Keep the caller's scope so the kernel build gets its module signing flags.
        callPackage =
          path: args: release:
          original.callPackage path (args // { inherit (original) callPackage; }) (
            release
            // {
              version = "2.4.5";
              kernelMaxSupportedMajorMinor = "7.3";
              hash = "sha256-rKMz08ypffHFvbgcCWW8SYW+xotu65tZ6g1fai4XFu0=";
            }
          );
      })
    else
      pkg;
in
{
  zfs_2_4 = bump prev.zfs_2_4;
  zfs_unstable = bump prev.zfs_unstable;
  zfs = if prev.zfs.kernelModuleAttribute == "zfs_2_4" then final.zfs_2_4 else prev.zfs;

  kernelPackagesExtensions = prev.kernelPackagesExtensions ++ [
    (_: kernelPrev: {
      zfs_2_4 = bump kernelPrev.zfs_2_4;
      zfs_unstable = bump kernelPrev.zfs_unstable;
    })
  ];
}
