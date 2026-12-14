#!/usr/bin/env bash

resolved_path() {
  local path="$1"
  while [[ -L "$path" ]]; do
    path="$(readlink "$path")"
  done
  echo "$path"
}

resolved_cue="$(resolved_path "$1")"
pattern="/nix/store/*/bin/cue"

if [[ "$resolved_cue" != $pattern ]]; then
  echo "error: Expected Nix provided CUE toolchain, '$pattern', got '$resolved_cue'" >&2
  exit 1
fi
