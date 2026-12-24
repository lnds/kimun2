#!/usr/bin/env bash
# Compares `report` in km and km2 file by file on a real tree, and traces
# each difference to the command behind its section (tools/report-files.jq).
#
#   tools/report-files.sh [--km2 PATH] DIR [filters...]
#
# Exit status: 0 when the lines, the duplication and the indentation are the
# same and every other difference is explained, 1 otherwise.
set -u

KM2=./km2
if [ "${1:-}" = "--km2" ]; then
  KM2=$2
  shift 2
fi
dir=${1:?usage: tools/report-files.sh [--km2 PATH] DIR [filters...]}
shift
args=("$@" "$dir")

run() { "$@" --format json "${args[@]}" 2>/dev/null; }

out=$(jq -rn \
  --slurpfile a <(run km report --full) --slurpfile b <(run "$KM2" report --full) \
  --slurpfile ha <(run km hal) --slurpfile hb <(run "$KM2" hal) \
  --slurpfile ca <(run km cycom) --slurpfile cb <(run "$KM2" cycom) \
  --slurpfile ma <(run km mi) --slurpfile mb <(run "$KM2" mi) \
  --slurpfile va <(run km miv) --slurpfile vb <(run "$KM2" miv) \
  -f "$(dirname "$0")/report-files.jq") || exit 1
printf '%s\n' "$dir" "$out"
! printf '%s\n' "$out" | grep -qE '^(UNEXPLAINED|ASTRAY|ONLY)'
