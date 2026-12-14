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
# Stage on the destination filesystem, out of the registry's search path.
work=$(mktemp -d "$base/plugins/.coinpaper-install.XXXXXXXX")
stage="$work/plugin"
identity=""
cleanup() {
    local status=$?
    trap - EXIT INT TERM HUP
    if [[ -n "$identity" && ! -e "$stage" && -d "$dest" && ! -L "$dest" ]] &&
            [[ $(stat -c '%d:%i' "$dest") == "$identity" ]]; then
        mv -T -- "$dest" "$stage"
        omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
    fi
    rm -rf -- "$work"
    exit "$status"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP
mkdir -p "$stage/scripts"
cp -r ./*.qml ./*.js ./*.frag ./*.qsb ./manifest.json ./assets.json ./LICENSE ./theme ./previews ./i18n ./data "$stage/"
cp scripts/*.py "$stage/scripts/"
omarchy plugin validate "$stage"
identity=$(stat -c '%d:%i' "$stage")
mv -Tn -- "$stage" "$dest"
if [[ -e "$stage" ]]; then
    echo "$dest appeared during installation. Refusing to replace it." >&2
    exit 1
fi
omarchy-shell shell rescanPlugins >/dev/null
for attempt in {1..40}; do
    if omarchy plugin list --json | jq -e --arg id "$id" 'any(.[]; .id == $id)' >/dev/null; then
        omarchy plugin enable "$id" --section right
        identity=""
        exit 0
    fi
    sleep 0.1
done
echo "The shell did not discover $id. Rolling back." >&2
exit 1
