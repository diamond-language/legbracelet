#!/usr/bin/env bash
# Installs this repository's cuts into PROJECT/cuts, each packed and verified by facet the way
# the registry would serve it, so tests load exactly what would be published. Dependencies that
# live elsewhere (such as `terminal` from the d6 repository) come from the registry first.
#
#   tools/install_local_cuts.sh PROJECT
#
# Uses FACET_BIN, or facet on PATH, and DIAMOND_BIN, or d6 on PATH.
set -euo pipefail
if [[ $# -ne 1 ]]; then
    echo 'usage: tools/install_local_cuts.sh <project-directory>' >&2
    exit 64
fi
root="$(cd "$(dirname "$0")/.." && pwd)"
facet="${FACET_BIN:-facet}"
d6="${DIAMOND_BIN:-d6}"
mkdir -p "$1"
project="$(cd "$1" && pwd)"
export LC_ALL=C

names=()
for directory in "$root"/*/; do
    directory="${directory%/}"
    [[ -f "$directory/Cutfile" ]] && names+=("${directory##*/}")
done
[[ ${#names[@]} -gt 0 ]] || { echo 'no cuts found' >&2; exit 65; }

# Dependencies not in this repository, with their ranges, from the registry.
external="$("$d6" "$root/tools/external_dependencies.d6" "$root" "${names[@]}")"
if [[ -n "$external" ]]; then
    printf '{"name": "local-cut-tests", "version": "0.0.0", "dependencies": %s}\n' "$external" > "$project/Cutfile"
    (cd "$project" && "$facet" install >/dev/null)
fi

mkdir -p "$project/cuts"
stage="$(mktemp -d "$project/cuts/.local.XXXXXXXX")"
trap 'rm -rf -- "$stage"' EXIT
for name in "${names[@]}"; do
    archive="$stage/$name.tar"
    "$facet" check "$root/$name" >/dev/null
    "$facet" pack "$root/$name" "$archive" >/dev/null
    digest="$(openssl dgst -sha256 "$archive" | awk '{print $NF}')"
    "$facet" verify "$archive" --sha256 "$digest" >/dev/null
    mkdir "$stage/$name"
    tar -xf "$archive" -C "$stage/$name"
done
for name in "${names[@]}"; do
    rm -rf -- "$project/cuts/$name"
    mv -- "$stage/$name" "$project/cuts/$name"
done
echo "installed ${#names[@]} local cuts in $project/cuts"
