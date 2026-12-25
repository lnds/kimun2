#!/usr/bin/env bash
# Compares `knowledge` in km and km2 file by file on a real repository,
# with and without following copies and with a window of activity, then what
# each author owns and the bus factor.
#
#   tools/knowledge-files.sh [--km2 PATH] DIR [filters...]
#
# Exit status: 0 when every file, author and contributor is the same, 1
# otherwise.
set -u

KM2=./km2
if [ "${1:-}" = "--km2" ]; then
  KM2=$2
  shift 2
fi
dir=${1:?usage: tools/knowledge-files.sh [--km2 PATH] DIR [filters...]}
shift
filters=("$@")
status=0

# One entry per line, so that a difference names its file or its author.
entries() { jq -cS 'if type == "array" then .[] else (del(.contributors), .contributors[]) end'; }

measured() {
  local out=$1; shift
  "$@" --format json ${filters[@]+"${filters[@]}"} "$dir" 2> "$out.err" | entries > "$out"
}

same() {
  measured "$TMP/km" km knowledge "$@"
  measured "$TMP/km2" "$KM2" knowledge "$@"
  if [ -s "$TMP/km" ] && diff "$TMP/km" "$TMP/km2" > "$TMP/diff" \
    && diff "$TMP/km.err" "$TMP/km2.err" >> "$TMP/diff"; then
    echo "SAME  $(wc -l < "$TMP/km" | tr -d ' ') entries  knowledge $*"
  else
    echo "DIFF  knowledge $*"
    head -20 "$TMP/diff"
    status=1
  fi
}

TMP=$(mktemp -d "${TMPDIR:-/tmp}/km2-knowledge.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

echo "$dir"
same
same --no-copies --sort-by risk
same --since 6m --sort-by diffusion
same --since 6m --summary
same --since 6m --bus-factor
exit $status
