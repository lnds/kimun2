# What the differential tests on git repositories share: a temporary
# directory for them, and the comparison of km and km2 on one. Sourced with
# KM2 as its argument; each comparison that fails sets `status` to 1.

KM2=$(cd "$(dirname "${1:-./km2}")" && pwd)/$(basename "${1:-./km2}")
TMP=$(mktemp -d "${TMPDIR:-/tmp}/km2-diff-refs.XXXXXX")
trap 'chmod -R u+rw "$TMP"; rm -rf "$TMP"' EXIT
status=0

git_q() { git --literal-pathspecs -c user.email=t@example.com -c user.name=t -c commit.gpgsign=false \
  -c protocol.file.allow=always "$@" > /dev/null 2>&1; }

commit() { git_q -C "$1" add -A && git_q -C "$1" commit -qm "$2"; }

# The temporary directory each tool writes a ref to has a random name.
unref() { sed -E 's#[^ ]*/(\.tmp[A-Za-z0-9]+|km2-ref\.[A-Za-z0-9]+/tree)/#<ref>/#g'; }

compare() {
  local dir=$1; shift
  local a b
  a=$(cd "$dir" && km "$@" 2>&1 | unref; echo "exit ${PIPESTATUS[0]}")
  b=$(cd "$dir" && "$KM2" "$@" 2>&1 | unref; echo "exit ${PIPESTATUS[0]}")
  if [ "$a" == "$b" ]; then
    echo "SAME  [$(basename "$dir")] $*"
  else
    echo "DIFF  [$(basename "$dir")] $*"
    diff <(echo "$a") <(echo "$b") | head -10
    status=1
  fi
}

# An accepted difference: km and km2 each give the output expected of them
# (each ends with its exit code).
differ() {
  local dir=$1 want_km=$2 want_km2=$3; shift 3
  local a b
  a=$(cd "$dir" && km "$@" 2>&1 | unref; echo "exit ${PIPESTATUS[0]}")
  b=$(cd "$dir" && "$KM2" "$@" 2>&1 | unref; echo "exit ${PIPESTATUS[0]}")
  if [ "$a" == "$want_km" ] && [ "$b" == "$want_km2" ]; then
    echo "DIFFERS AS PINNED  [$(basename "$dir")] $*"
  else
    echo "UNEXPECTED  [$(basename "$dir")] $*"
    diff <(echo "$want_km") <(echo "$a") | sed 's/^/  km  /' | head -6
    diff <(echo "$want_km2") <(echo "$b") | sed 's/^/  km2 /' | head -6
    status=1
  fi
}

# Only the exit code: the text of a usage error is ahu.cli's, not clap's.
exits() {
  local dir=$1 want=$2; shift 2
  local a b
  (cd "$dir" && km "$@" > /dev/null 2>&1); a=$?
  (cd "$dir" && "$KM2" "$@" > /dev/null 2>&1); b=$?
  if [ "$a" == "$want" ] && [ "$b" == "$want" ]; then
    echo "SAME  [$(basename "$dir")] $* (exit $want)"
  else
    echo "DIFF  [$(basename "$dir")] $*: km $a, km2 $b, expected $want"
    status=1
  fi
}
