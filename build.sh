#!/bin/sh
# Build every theme from the upstream tinted-theming schemes.
#
# [[schemes.extras]] are deliberately not built: tinty renders them into the
# user's clone at apply time, so committed copies would only make it dirty.
#
# The update workflow runs this same script with the same tinty version, so
# local and CI builds produce the same files. It uses its own tinty config and
# data dir (.cache/tinty), never the user's.
set -eu
cd "$(dirname "$0")"

# --- repo-specific ---------------------------------------------------------
OUT="taskwarrior"
EXT="theme"
pre_build() { ./gen-templates.sh; }
post_build() { uv run python -I quantize.py "$OUT"/; }
# ---------------------------------------------------------------------------

data=.cache/tinty
schemes="$data/scheme-repos/schemes"

# Fetch or update the scheme repos; fall back to the cache when offline.
if ! tinty sync --quiet -c tinty.toml -d "$data"; then
  [ -d "$schemes" ] || exit 1
  echo "build.sh: tinty sync failed; building from cached schemes" >&2
fi

pre_build
# Rebuild from scratch so removed or renamed schemes don't linger.
rm -f "$OUT"/*."$EXT"
tinty build --quiet -c tinty.toml -d "$data" .
post_build
echo "build.sh: $(find "$OUT" -name "*.$EXT" | wc -l) $OUT/*.$EXT"
