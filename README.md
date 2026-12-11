# Flock apps for Nix

Volière, the Flock apps hub, for NixOS and Nix on Linux (`x86_64-linux`, `aarch64-linux`).

```bash
nix run github:flockcap/nix
```

To keep it installed:

```bash
nix profile install github:flockcap/nix
```

In a NixOS or home-manager flake:

```nix
{
  inputs.flock.url = "github:flockcap/nix";

  # in a module, with `flock` passed in from the flake's inputs:
  environment.systemPackages = [ flock.packages.${pkgs.system}.voliere ];
}
```

There is also `overlays.default`, which adds `pkgs.voliere` to your own nixpkgs (it must allow
unfree packages).

## What you get

The package is the AppImage Flock publishes at dl.flock.holdings, pinned by SHA-256 and run in an
FHS environment. The apps Volière installs go to `~/.local/share/flock/apps` as ordinary Linux
binaries; Volière starts them inside the same environment, so they run on NixOS.

## Updates

Volière doesn't update itself here: it can't write to the Nix store. A new version arrives when
this repo's pin moves and you update your input:

```bash
nix flake update flock        # in your configuration
nix profile upgrade --all     # for `nix profile install`
```

The apps inside Volière still update on their own.

## How the pin moves

Nobody has to do anything. Every hour a workflow here (`.github/workflows/update.yml`) reads Flock's
public download list, and when a version changed it checks each download against its hash and
commits the new `pkgs/voliere/pins.json`. Flock's by-hand release script starts the same workflow
right after it uploads. Platforms are published separately, so the two systems can be one release apart.

To move it now: run the `update` workflow from the Actions tab, or `./update.sh`, then commit and push.

GitHub switches a scheduled workflow off after 60 days without a commit in the repo. If the pin
stops moving, turn the workflow back on in the Actions tab.
