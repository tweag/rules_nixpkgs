#!/usr/bin/env bash
set -euo pipefail

# copy files, passed as pairs of source and target locations, to the workspace
# directory the calling rule is run from
while (($#)); do
  # write a fresh file: generated sources are read-only, and `cp` would keep that
  cat "$1" > "$BUILD_WORKSPACE_DIRECTORY/$2"
  shift; shift
done
