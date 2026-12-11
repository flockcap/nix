#!/usr/bin/env bash
# Points the flake at the Volière builds that are live now. Reads Flock's public download
# list (the one id.flock.holdings/download uses) and rewrites pkgs/voliere/pins.json.
# Needs curl and jq. Run it after a Volière release, then commit the result.
set -euo pipefail
cd "$(dirname "$0")"

feed=https://dl.flock.holdings/voliere/stable/installers.json
out=pkgs/voliere/pins.json

curl -fsS "$feed" | jq -S '
  { "linux-x86_64": "x86_64-linux", "linux-aarch64": "aarch64-linux" } as $systems
  | [ .installers[]
      | select(.format == "appimage" and $systems[.platform] != null)
      | { key: $systems[.platform], value: { version, url, sha256 } } ]
  | from_entries
  | if length == 0 then error("no AppImage in the download list") else . end
' > "$out.new"
mv "$out.new" "$out"

jq -r 'to_entries[] | "\(.key) \(.value.version)"' "$out"
