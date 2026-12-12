{
  description = "pbek's machines";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.11";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";
    pia.url = "github:pia-foss/manual-connections";
    pia.flake = false;
    catppuccin.url = "github:catppuccin/nix";
    # Read the palette as source data without building a Catppuccin port during evaluation.
    catppuccin-palette = {
      url = "github:catppuccin/palette/07d02aa110ef9eb7e7427afca5c73ba9cf7f8ebd";
      flake = false;
    };
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nixbit.url = "github:pbek/nixbit/release";
    nixbit.inputs.nixpkgs.follows = "nixpkgs";
    nixhostforge.url = "github:pbek/nixhostforge/release";
    nixhostforge.inputs.nixpkgs.follows = "nixpkgs";
    uncrash.url = "github:pbek/uncrash/release";
    uncrash.inputs.nixpkgs.follows = "nixpkgs";
    nix-jetbrains-plugins.url = "github:nix-community/nix-jetbrains-plugins";
    tokstat.url = "github:pbek/tokstat/release";
    tokstat.inputs.nixpkgs.follows = "nixpkgs";
    zfsguard.url = "github:pbek/zfsguard";
    zfsguard.inputs.nixpkgs.follows = "nixpkgs";
    kanboard-cli.url = "github:digital-blueprint/kanboard-cli";
    kanboard-cli.inputs.nixpkgs.follows = "nixpkgs";
    qownnotes-tui.url = "github:qownnotes/qownnotes-tui/release";
    qownnotes-tui.inputs.nixpkgs.follows = "nixpkgs";
    # Use Hex's upstream Home Manager module with our existing flake inputs.
    hex = {
      url = "github:anomalyco/hex/v3.5.2";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-stable,
      ...
    }@inputs:

    let
      system = "x86_64-linux";
      overlaysDir = ./overlays;
      # Only top-level .nix files are auto-imported.
      overlaysFromDir = builtins.filter (x: x != null) (
        builtins.attrValues (
          builtins.mapAttrs (
            name: type:
            if type == "regular" && builtins.match ".*\\.nix$" name != null then
              import (overlaysDir + "/${name}")
            else
              null
          ) (builtins.readDir overlaysDir)
        )
      );
      # Only include user-defined overlays here (exclude the meta overlays-nixpkgs to avoid recursion)
      validOverlays = builtins.filter (x: builtins.isFunction x) overlaysFromDir;
      # Provide stable and unstable package sets as attributes of pkgs while ensuring our local overlays are also applied there.
      overlays-nixpkgs = final: _prev: {
        stable = import nixpkgs-stable {
          inherit system;
          config.allowUnfree = true;
          overlays = validOverlays;
        };
        unstable = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = validOverlays;
        };
        tokstat = inputs.tokstat.packages.${system}.default;
        # nixpkgs.hex is an unrelated hexdump tool; keep its attribute intact.
        hex-dictation = final.callPackage "${inputs.hex}/nix/package.nix" { };
        kanboard-cli = inputs.kanboard-cli.packages.${system}.default.overrideAttrs (_: {
          buildInputs = final.lib.optionals final.stdenv.hostPlatform.isLinux [ final.libsecret ];
          nativeBuildInputs = [
            final.go
            final.installShellFiles
          ]
          ++ final.lib.optionals final.stdenv.hostPlatform.isLinux [ final.pkg-config ];
        });
      };
      allOverlays = validOverlays ++ [ overlays-nixpkgs ];
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = allOverlays;
      };
    in
    {
      #     config = nixpkgs.config.systems.${builtins.currentSystem}.config;
      #     hostname = config.networking.hostName;
      #    nixosModules = import ./modules { inherit (nixpkgs) lib; };
      commonArgs = {
        lib-utils = import ./lib/utils.nix { inherit (nixpkgs) lib; };
        inherit inputs;
      };

      # Expose the hokage module for external consumption
      nixosModules = {
        hokage = import ./modules/hokage;
        default = import ./modules/hokage;
      };

      nixosConfigurations = import ./modules/host-composition {
        inherit inputs system allOverlays;
        inherit (self) commonArgs;
      };

      checks.x86_64-linux = {
        # Unstable (nixos-unstable) test using local overlay package
        qownnotes-unstable = pkgs.testers.runNixOSTest ./tests/qownnotes.nix;
      };

      packages.x86_64-linux = {
        inherit (pkgs)
          devenv
          fresh-editor
          hex-dictation
          himalaya
          kwi
          qownnotes
          rustdesk-flutter
          uutils-findutils
          wstunnel
          zerobyte
          ;
        kate = pkgs.kdePackages.kate;
        neochat = pkgs.kdePackages.neochat;
        qc = pkgs.callPackage ./pkgs/qc/default.nix { };
        qownnotes-stable = pkgs.stable.qownnotes;
        nixbit = pkgs.callPackage "${inputs.nixbit}/package.nix" { inherit (pkgs) kwi; };
        uncrash = inputs.uncrash.packages.${system}.default;
        tokstat = inputs.tokstat.packages.${system}.default;
        zfsguard = inputs.zfsguard.packages.${system}.default;
        inherit (pkgs) kanboard-cli;
        qownnotes-tui = inputs.qownnotes-tui.packages.${system}.default;
        inherit (pkgs)
          corgi
          lan-orangutan
          rhun
          ;
        inherit (pkgs) opencode openchamber;
      }
      // {
        # Generate Markdown docs for hokage module options
        hokage-options-md =
          let
            inherit (nixpkgs) lib;
            makeOptionsDoc = import (nixpkgs + "/nixos/lib/make-options-doc");
            # Minimal utils implementation needed by some modules during evaluation
            utilsStub = {
              removePackagesByName =
                list: excluded:
                lib.filter (
                  p: !(lib.any (q: (q.pname or q.name or "") == (p.pname or p.name or "")) excluded)
                ) list;
            };
            eval = lib.evalModules {
              modules = [
                { _module.check = false; }
                ./modules/hokage
              ];
              # Provide required special arguments used by the modules
              specialArgs = self.commonArgs // {
                inherit inputs pkgs;
                utils = utilsStub;
              };
            };
            # Patch problematic examples that reference removed kernels
            optionsHokagePatched =
              let
                oh = eval.options.hokage;
              in
              oh
              // {
                kernel = (oh.kernel or { }) // {
                  requirements = (oh.kernel.requirements or { }) // {
                    example = [ ];
                  };
                };
              };
            docs = makeOptionsDoc {
              inherit lib pkgs;
              options = optionsHokagePatched;
            };
          in
          docs.optionsCommonMark;
      };
    };
}
