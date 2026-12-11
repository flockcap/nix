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

## Moving the pin (maintainers)

After a Volière release is live:

```bash
./update.sh
git commit -am "voliere: $(jq -r '[.[].version] | unique | join(", ")' pkgs/voliere/pins.json)"
git push
```

`update.sh` reads the public download list and rewrites `pkgs/voliere/pins.json`. Platforms are
published separately, so the two systems can be one release apart.
