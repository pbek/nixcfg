{
  nixos.hokage.features.system."zfs.nix" =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      inherit (config) hokage;
      cfg = hokage.zfs;
      datasetRootPart =
        if cfg.datasetRootName != "" then
          "/${cfg.datasetRootName}"
        else
          (if cfg.encrypted then "/encrypted" else "");
      homeDataset = "${cfg.poolName}${datasetRootPart}/home";

      inherit (lib)
        mkEnableOption
        mkOption
        types
        ;
    in
    {
      options.hokage.zfs = {
        enable = mkEnableOption "ZFS support";
        hostId = mkOption {
          type = types.str;
          description = "Host ID for ZFS, generate with 'just zfs-generate-host-id'";
        };
        poolName = mkOption {
          type = types.str;
          default = "zroot";
          description = "Name of your ZFS pool";
        };
        datasetRootName = mkOption {
          type = types.str;
          default = "";
          example = "root";
          description = "Name of the root dataset of the ZFS pool";
        };
        encrypted = mkOption {
          type = types.bool;
          default = true;
          description = "Define if the ZFS datasets are encrypted";
        };
        arcMax = mkOption {
          type = types.int;
          default = 1536 * 1024 * 1024; # 1.5GB
          description = "Maximum size of ARC (Adaptive Replacement Cache) in bytes";
        };
        arcDnodeLimit = mkOption {
          type = types.nullOr types.ints.positive;
          default = null;
          example = 512 * 1024 * 1024;
          description = "ARC dnode pruning threshold in bytes. Leave unset to use the OpenZFS default.";
        };
        maxKernelVersion = lib.mkOption {
          type = lib.types.package;
          # OpenZFS 2.4.5 supports up to Linux 7.3.
          default = pkgs.linuxKernel.packages.linux_7_3.kernel;
          description = "Maximum allowed kernel package for ZFS";
          readOnly = true;
        };
        useUnstable = mkOption {
          type = types.bool;
          default = false;
          description = "Use zfs_unstable instead of zfs from the kernel's package set.";
        };
        devNodes = mkOption {
          type = types.str;
          default = "";
          example = "/dev/disk/by-path";
          description = ''
            Override boot.zfs.devNodes to control which directory ZFS scans for
            pool devices. Useful for VMs with virtio disks that do not reliably
            appear under /dev/disk/by-id (the ZFS default).  Leave empty to keep
            the ZFS default.
          '';
        };
      };

      config = lib.mkIf cfg.enable {
        services.zfs.autoScrub.enable = true;
        networking.hostId = cfg.hostId;
        nixpkgs.overlays = [ (import ../hokage/overlays/zfs-2.4.5.nix) ];

        # Use the latest kernel version possible for ZFS or the latest kernel
        hokage.kernel.requirements = [ cfg.maxKernelVersion ];

        boot = {
          # Set maximum ARC size to prevent the Early OOM from killing processes
          # https://wiki.nixos.org/wiki/ZFS#Tuning_Adaptive_Replacement_Cache_size
          kernelParams = [
            "zfs.zfs_arc_max=${builtins.toString cfg.arcMax}"
          ]
          ++ lib.optional (
            cfg.arcDnodeLimit != null
          ) "zfs.zfs_arc_dnode_limit=${builtins.toString cfg.arcDnodeLimit}";

          supportedFilesystems = [ "zfs" ];
          zfs.requestEncryptionCredentials = lib.mkIf cfg.encrypted true;
          zfs.package = if cfg.useUnstable then pkgs.zfs_unstable else pkgs.zfs;
          zfs.devNodes = lib.mkIf (cfg.devNodes != "") cfg.devNodes;
          # Silence warning https://github.com/nix-community/disko/issues/1255
          zfs.forceImportRoot = true;
          loader.grub = {
            enable = true;
            zfsSupport = true;
            efiSupport = true;
            efiInstallAsRemovable = true;
            mirroredBoots = [
              {
                devices = [ "nodev" ];
                path = "/boot";
              }
            ];
          };
        };

        # Add the sanoid service to take snapshots of the ZFS datasets
        services.sanoid = {
          enable = true;
          templates = {
            hourly = {
              autoprune = true;
              autosnap = true;
              daily = 7;
              hourly = 24;
              monthly = 0;
            };
          };
          datasets = {
            ${homeDataset} = {
              useTemplate = [ "hourly" ];
            };
          };
        };

        environment.systemPackages = with pkgs; [
          httm # CLI Time Machine
        ];
      };
    };
}
