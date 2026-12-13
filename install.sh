#!/bin/bash
# Install a local development checkout without touching any previous theme.
set -euo pipefail
cd "$(dirname "$0")"
id=org.dusec.coinpaper
base="$HOME/.config/omarchy"
dest="$base/plugins/$id"
omarchy plugin validate .
if [[ -e "$dest" || -L "$dest" ]]; then
    echo "$dest already exists. Refusing to replace it." >&2
    exit 1
fi
mkdir -p "$base/plugins"
if [[ -f "$base/shell.json" ]]; then
    backup=$(mktemp "$base/shell.json.before-coinpaper.XXXXXXXX")
    cp -p "$base/shell.json" "$backup"
    echo "Saved $backup"
fi
mkdir "$dest"
cp -r ./*.qml ./*.js ./*.frag ./*.qsb ./manifest.json ./assets.json ./LICENSE ./theme ./previews ./i18n "$dest/"
mkdir "$dest/scripts"
cp scripts/*.py "$dest/scripts/"
omarchy-shell shell rescanPlugins >/dev/null
for attempt in {1..40}; do
    if omarchy plugin list --json | jq -e --arg id "$id" 'any(.[]; .id == $id)' >/dev/null; then
        omarchy plugin enable "$id" --section right
        exit
    fi
    sleep 0.1
done
echo "Plugin copied, but the shell did not discover $id." >&2
exit 1
