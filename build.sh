#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
for shader in aurora.frag curtains.frag; do
    /usr/lib/qt6/bin/qsb --qt6 -o "$shader.qsb" "$shader"
done
