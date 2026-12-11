{
  description = "Flock apps for Nix and NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      # Volière is a prebuilt, proprietary binary, so nixpkgs calls it unfree. Allowing that here,
      # for this flake's own packages only, lets `nix run` work without flags.
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
      forAll = f: nixpkgs.lib.genAttrs systems (system: f (pkgsFor system));
    in
    {
      packages = forAll (pkgs: rec {
        voliere = pkgs.callPackage ./pkgs/voliere { };
        default = voliere;
      });

      # For a NixOS or home-manager configuration: `nixpkgs.overlays = [ flock.overlays.default ];`
      # then `pkgs.voliere` (your own nixpkgs must allow unfree packages).
      overlays.default = final: _prev: { voliere = final.callPackage ./pkgs/voliere { }; };
    };
}
