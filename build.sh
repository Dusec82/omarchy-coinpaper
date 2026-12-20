#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
exec bash runtime/core/build.sh
