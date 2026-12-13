# AGENTS.md

This file is a quick orientation guide for coding agents working in this repository.

## What this repo is

- Personal multi-host NixOS flake for desktops, laptops, servers, and test VMs.
- Main entrypoint is `flake.nix`.
- Host-level configs are composed from shared modules plus per-host files under `hosts/`.
- The custom shared module set is `modules/hokage` (also exported as `nixosModules.hokage`).

## Where hosts are configured

Each host lives under `hosts/<host>/`:

- `configuration.nix` registers `nixos.hosts.<host>` with a `hardware` path, a
  base `profile`, the host's NixOS `configuration`, and any `extraModules`.
  The registration key becomes the flake output name and the default
  `hokage.hostName`; override the latter only if the machine needs a different name.
- `hardware-configuration.nix` holds the hardware settings separately.
- Standalone disk layouts, shared helper modules, and install files may live alongside them.

To add a host, create these two main files; no central registry edit is needed.

## Host composition model

- `modules/host-composition/default.nix` imports `hosts/*/configuration.nix`
  and discovers shared profiles and add-ons under its own directory. All of
  these participate in the same top-level `lib.evalModules` evaluation.
- The `common` profile includes Home Manager, Catppuccin, agenix, Hokage, and
  overlays. `serverHome` and `serverRemote` build on it and select the server
  defaults explicitly. `desktop` selects the `plasma` add-on and adds Nixbit,
  Uncrash, and ZFSGuard; `rogAlly` builds on `desktop` and defaults the role to
  `ally`. Standalone Hokage still chooses server defaults from `hokage.role`
  and enables Plasma according to `hokage.useGraphicalSystem`.
- Each host imports its base profile, hardware and host configuration files,
  then any `extraModules` such as the `disko` or `rogAllyHardware` add-ons. Keep these
  modules in a flat ordered list: extra `imports` layers can change merge order.
- `modules/features/` contains top-level modules for Hokage's system, language,
  and program features. A feature can contribute both NixOS and Home Manager
  modules. The public Hokage export evaluates the same registry independently.
- Keep each feature's registration key stable. The Hokage adapter uses the
  original group and filename order so list-valued settings merge as before.

## Useful paths

- `flake.nix`: inputs, overlays, flake outputs, checks, exported packages.
- `modules/host-composition/`: shared profiles, add-ons, and host assembly.
- `hosts/`: per-machine configs.
- `modules/hokage/`: shared NixOS options and defaults used by most machines.
- `pkgs/`: local package definitions/overlays.
- `overlays/`: custom overlay files loaded automatically from directory.
- `secrets/`: agenix-encrypted secrets and recipient mapping (`secrets/secrets.nix`).
- `tests/qownnotes.nix`: NixOS test in flake checks.
- `justfile`: daily workflows (build/switch/check, cache push, docs, tests, maintenance).

## Common workflows for agents

- Build/check one host:
  - `just check-host <hostname>`
  - `just build-host <hostname>`
- Work on current machine:
  - `just check`
  - `just build`
  - `just switch`
- Validate all declared hosts (eval-level check):
  - `just check-all`
- Run tests:
  - `just test-qownnotes`

Prefer `just` recipes over inventing ad-hoc commands when possible.

## Secrets and safety notes

- Never commit plaintext secrets.
- Encrypted files live in `secrets/*.age`; recipients are managed via `secrets/secrets.nix`.
- After adding a new host that needs secrets, rekey agenix secrets (see `README.md` and `just rekey`).
- Avoid changing hostnames casually; host names are used as flake output keys and deployment targets.

## Conventions to follow

- Keep changes scoped to the relevant host/module/package.
- If you add a new host option, prefer implementing it in `modules/hokage` so it is reusable.
- If you add a host to `hosts/`, ensure it appears in the flake's `nixosConfigurations` output.
- If changing shared behavior, consider impact on both desktop and server hosts.

## Commit messages

Follow the existing history: use a prefixed subject, not an unprefixed sentence.

- Package version updates: `<package>: <old-version> -> <new-version>`
  (for example, `qownnotes: 26.11.9 -> 26.11.10`).
- Source pin updates: `<package>: update` or `<package>: update to <version>`.
- Flake updates: `flake: update` (optionally name the updated input).
- Other changes: `<type>(<scope>): <summary>` or `<type>: <summary>`, using types
  such as `fix`, `feat`, `chore`, `docs`, `ci`, or `build` and a relevant scope
  such as a host, module, or package.
- Multi-package maintenance: `chore(packages): update local packages and build dependencies`.
- Keep the summary concise, lowercase at the start, and without a trailing period.
  Separate any explanatory body from the subject with a blank line.
- When rewording, preserve existing trailers and the configured commit signing.

## Pointers

- High-level project usage: `README.md`
- Hokage option reference: `docs/hokage-options.md`
