#!/bin/bash
# Restore the binaries that are not tracked in git (listed in .gitignore under "CDN source pack") from the CDN (lock origin: prod; the dev CDN x-tmc-storez serves the same manifest, so no per-origin hash), by sha256.
# source.lock.json pins every source file of this repo (published with gs-cloud tools/publish_pack.sh --source-lock);
# the one fetcher is gs-bootstrap/tools/fetch_lock.sh. --keep-existing: only missing files are written, so a lock older
# than the tracked code never reverts it.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tool="${GS_BOOTSTRAP:-$HERE/../gs-bootstrap}/tools/fetch_lock.sh"
[ -x "$tool" ] || { echo "fetch-source: gs-bootstrap is not beside this checkout; clone it or set GS_BOOTSTRAP" >&2; exit 2; }
"$tool" "$HERE/source.lock.json" --root "$HERE" --keep-existing "$@"
# The source pack 0.1.0 still carries the old importing .import files: put the tracked skip markers back.
git -C "$HERE" checkout -q -- ':(glob)addons/zz_modern_weapons/assets/*.jpg.import' ':(glob)addons/zz_modern_weapons/assets/*.png.import'
