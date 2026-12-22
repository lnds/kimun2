#!/usr/bin/env bash
# Compares `score` in km and km2 file by file on a real tree, and tells
# what moved each file whose score differs (tools/score-files.jq).
#
#   tools/score-files.sh [--km2 PATH] DIR [filters...]
#
# Exit status: 0 when every file is scored by both and every difference is
# explained by an input of the score, 1 otherwise.
set -u

KM2=./km2
if [ "${1:-}" = "--km2" ]; then
  KM2=$2
  shift 2
fi
dir=${1:?usage: tools/score-files.sh [--km2 PATH] DIR [filters...]}
shift

every() { "$1" score --format json --bottom 100000000 "${@:2}" 2>/dev/null; }

out=$(jq -rn \
  --slurpfile a <(every km "$@" "$dir") \
  --slurpfile b <(every "$KM2" "$@" "$dir") \
  --slurpfile ac <(km cogcom --format json "$@" "$dir" 2>/dev/null) \
  --slurpfile bc <("$KM2" cogcom --format json "$@" "$dir" 2>/dev/null) \
  --slurpfile ah <(km hal --format json "$@" "$dir" 2>/dev/null) \
  --slurpfile bh <("$KM2" hal --format json "$@" "$dir" 2>/dev/null) \
  -f "$(dirname "$0")/score-files.jq") || exit 1
printf '%s\n' "$dir" "$out"
! printf '%s\n' "$out" | grep -qE '^(UNEXPLAINED|ONLY)'
