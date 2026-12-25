#!/usr/bin/env bash
# Compares `hotspots` in km and km2 file by file on a real repository, with
# each metric of --complexity, and traces each difference to the command
# that measures it (tools/hotspots-files.jq).
#
#   tools/hotspots-files.sh [--km2 PATH] DIR [filters...]
#
# Exit status: 0 when the commits and the indentation are the same and every
# other difference is explained, 1 otherwise.
set -u

KM2=./km2
if [ "${1:-}" = "--km2" ]; then
  KM2=$2
  shift 2
fi
dir=${1:?usage: tools/hotspots-files.sh [--km2 PATH] DIR [filters...]}
shift
args=("$@" "$dir")

run() { "$@" --format json "${args[@]}" 2>/dev/null; }

traced() {
  jq -rn --arg metric "$1" \
    --slurpfile a <(run km hotspots --complexity "$1") \
    --slurpfile b <(run "$KM2" hotspots --complexity "$1") \
    --slurpfile ca <(run km "$1") --slurpfile cb <(run "$KM2" "$1") \
    -f "$(dirname "$0")/hotspots-files.jq"
}

out=$(for metric in indent cycom cogcom; do traced "$metric" || echo "UNEXPLAINED  $metric: no output"; done)
printf '%s\n' "$dir" "$out"
! printf '%s\n' "$out" | grep -qE '^(UNEXPLAINED|ONLY)'
