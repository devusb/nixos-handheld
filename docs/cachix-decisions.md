# cachix decisions

Choices made while adding `.github/workflows/cachix-push.yml`.

## Trigger

The workflow runs on the `check_run` `completed` event and filters for `nixbot/nix-build` from the `buildbot-nix-devusb` app, with a `success` conclusion, on `main`. buildbot creates that check run already completed at the end of the build, so the event fires once per built commit. The job checks out the check run's `head_sha`, the commit buildbot built. `workflow_dispatch` runs it by hand on the selected ref. A `check_run` workflow only runs from the default branch's copy of the file.

## Source of paths

The job substitutes from the attic cache with the existing pull-only `ATTIC_*` secrets and `skip-push: true`, so the runner downloads what buildbot built rather than rebuilding it. Paths missing from attic are built on the runner.

## What is pushed

Each `device` matrix entry builds `checks.aarch64-linux.nixos-<device>` (the system toplevel) and `packages.aarch64-linux.<device>-image`, and pipes the recursive closure of both into `cachix push`. cachix-action runs with `skipPush: true`, which leaves its own post-build push off, so only those closures are pushed. It installs cachix with `installCommand: nix profile add nixpkgs#cachix`, because attic-action installs attic with `nix profile add` and cachix-action's default `nix-env` install refuses a profile created that way.

The image file references the store paths inside the system, so its closure includes the system's packages but not the `nixos-system-*` toplevel itself; the toplevel is pushed so that `nixos-rebuild` and modified configurations substitute. The rg28xx image is 2.3 GB compressed, and the cache was 2.36 GB after the first rg28xx push. The cache is on the free tier (5 GB), which does not hold both images, so the matrix lists only rg28xx. rg28xx evaluates without import-from-derivation, so the cached image builds on hosts with no aarch64-linux builder; r36h evaluation builds `linux-rk3326-config` during evaluation.

## Consumer side

`flake.nix` lists the cache in `nixConfig.extra-substituters` and `extra-trusted-public-keys`. Users accept the flake config when prompted or pass `--accept-flake-config`.

## Secrets

`CACHIX_AUTH_TOKEN` is a repository secret for the `nixos-handheld` cache.
