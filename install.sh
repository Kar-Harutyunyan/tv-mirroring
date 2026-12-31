#!/bin/bash
# Installs TV mirroring on an Omarchy laptop. Safe to run again.
set -e
cd "$(dirname "$(readlink -f "$0")")"

install -Dm755 tv-mirror "$HOME/.local/bin/tv-mirror"

plugin="$HOME/.config/omarchy/plugins/karen.tv-mirror"
mkdir -p "$plugin"
cp -r plugin/. "$plugin/"

bindings="$HOME/.config/hypr/bindings.lua"
if ! grep -q 'tv-mirror toggle' "$bindings"; then
  cp "$bindings" "$bindings.bak.$(date +%s)"
  cat >>"$bindings" <<'LUA'

-- TV mirroring keys (TV is the main screen, see ~/.local/bin/tv-mirror)
o.rebind("SUPER + CTRL + ALT + Delete", "Toggle TV mirroring", os.getenv("HOME") .. "/.local/bin/tv-mirror toggle")
LUA
fi

hyprctl reload
omarchy bar put karen.tv-mirror --after omarchy.bluetooth
omarchy restart shell
echo "Done. Click the cast icon in the top bar to mirror to the TV."
