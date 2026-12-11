# Volière, the Flock apps hub: the AppImage Flock publishes, unpacked and run in an FHS
# environment. The apps Volière installs are ordinary Linux binaries under
# ~/.local/share/flock/apps; Volière starts them itself, so they run in the same environment
# and find the loader and libraries they expect, which they would not on plain NixOS.
{
  lib,
  stdenv,
  appimageTools,
  fetchurl,
  makeDesktopItem,
}:
let
  pname = "voliere";
  # Written by ../../update.sh from Flock's download list; one entry per system, each with its
  # own version (platforms are published separately and can be a release apart).
  pins = lib.importJSON ./pins.json;
  system = stdenv.hostPlatform.system;
  pin = pins.${system} or (throw "voliere: no build for ${system}");
  inherit (pin) version;

  src = fetchurl {
    inherit (pin) url sha256;
  };
  contents = appimageTools.extract { inherit pname version src; };

  # Named after the Wayland app id of Volière's windows ("voliere"), so desktops match the
  # window to this entry. The scheme handler is how the browser hands sign-in back.
  desktopItem = makeDesktopItem {
    name = pname;
    desktopName = "Volière";
    comment = "Install and update Flock apps";
    exec = "voliere %u";
    icon = pname;
    categories = [ "Development" ];
    mimeTypes = [ "x-scheme-handler/voliere" ];
    startupWMClass = pname;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # Volière can't replace itself in the Nix store: updates come from this flake.
  profile = ''
    export VOLIERE_MANAGED_BY=Nix
  '';

  extraInstallCommands = ''
    install -Dm444 ${desktopItem}/share/applications/${pname}.desktop -t $out/share/applications
    if [ -d ${contents}/usr/share/icons ]; then
      mkdir -p $out/share
      cp -r --no-preserve=mode ${contents}/usr/share/icons $out/share/icons
    fi
  '';

  meta = {
    description = "Install and update Flock apps";
    homepage = "https://flock.holdings";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames pins;
    mainProgram = pname;
  };
}
