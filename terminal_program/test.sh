#!/usr/bin/env bash
set -euo pipefail

# Requires d6 on PATH, or DIAMOND_BIN pointing at one
# (`make test` from the repo root sets this up). The tests load
# the terminal_paint cut, so they run in a scratch project with the local cuts installed.
d6="${DIAMOND_BIN:-d6}"
root="$(cd "$(dirname "$0")/.." && pwd)"
project="$(mktemp -d)"
trap 'rm -rf "$project"' EXIT
"$root/tools/install_local_cuts.sh" "$project" >/dev/null
cd "$project"
FIXTURES="$root/terminal_program/test/fixtures" "$d6" "$root/terminal_program/test/terminal_program_test.d6"
