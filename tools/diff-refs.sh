#!/usr/bin/env bash
# Differential tests that need git history: builds small repositories in a
# temporary directory, one per situation, and compares km and km2 on them,
# output and exit code. Covers what `dups --fail-on-increase` must measure
# alike at the ref and in the working tree: files under `export-ignore`,
# `export-subst`, end-of-line attributes, a submodule, a repository cloned
# inside the tree, a PATH that is a file, and `[walk] submodules = true`.
#
#   tools/diff-refs.sh [KM2]
#
# Exit status: 0 when every case matches, 1 otherwise.
set -u

KM2=$(cd "$(dirname "${1:-./km2}")" && pwd)/$(basename "${1:-./km2}")
TMP=$(mktemp -d "${TMPDIR:-/tmp}/km2-diff-refs.XXXXXX")
trap 'rm -rf "$TMP"' EXIT
status=0

BODY='fn process() {
    let x = read();
    let y = transform(x);
    write(y);
    log("done");
    cleanup();
}'

git_q() { git -c user.email=t@example.com -c user.name=t -c commit.gpgsign=false \
  -c protocol.file.allow=always "$@" > /dev/null 2>&1; }

# A repository at $1 with one copy of the block in lib/a.rs and other code.
base() {
  mkdir -p "$1/lib"
  git_q init -q "$1"
  printf '%s\n' "$BODY" > "$1/lib/a.rs"
  printf 'fn other() {\n    let a = 1;\n}\n' > "$1/lib/b.rs"
}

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

# A copy under export-ignore, and an export-subst file, at both commits.
r=$TMP/export-ignore
base "$r"; mkdir -p "$r/ignored"
printf '%s\n' "$BODY" > "$r/ignored/copy.rs"
printf 'ignored/ export-ignore\nlib/subst.rs export-subst\nlib/crlf.rs text eol=crlf\n' > "$r/.gitattributes"
printf '// $Format:%%H$\nfn s() {}\n' > "$r/lib/subst.rs"
printf 'fn c() {}\nfn d() {}\n' > "$r/lib/crlf.rs"
commit "$r" one
compare "$r" dups --fail-on-increase HEAD --format terse .
printf '%s\n' "$BODY" > "$r/lib/c.rs"; commit "$r" two
compare "$r" dups --fail-on-increase HEAD~1 --format terse .
compare "$r" dups --fail-on-increase HEAD~1 --format terse lib
compare "$r" dups --fail-on-increase HEAD --format short .

# A submodule holding a copy, at both commits.
s=$TMP/sub-origin
mkdir -p "$s"; git_q init -q "$s"; printf '%s\n' "$BODY" > "$s/copy.rs"; commit "$s" sub
r=$TMP/submodule
base "$r"
git_q -C "$r" -c protocol.file.allow=always submodule add -q "$s" sub
commit "$r" one
compare "$r" dups --format short .
compare "$r" dups --fail-on-increase HEAD --format terse .
compare "$r" loc --list-excluded .
printf '%s\n' "$BODY" > "$r/lib/c.rs"; commit "$r" two
compare "$r" dups --fail-on-increase HEAD~1 --format terse .
compare "$r" dups --fail-on-increase HEAD~1 -r .

# A repository cloned inside the tree, not a submodule: untracked there.
r=$TMP/nested-clone
base "$r"; commit "$r" one
git_q clone -q "$s" "$r/vendored"
compare "$r" dups --format short .
compare "$r" dups --fail-on-increase HEAD --format terse .
compare "$r" loc --list-excluded .

# A PATH that is a file, with a directory or a bare name.
compare "$TMP/export-ignore" dups --fail-on-increase HEAD --format terse lib/a.rs
compare "$TMP/export-ignore" dups --fail-on-increase HEAD~1 --format terse lib/c.rs
compare "$TMP/export-ignore/lib" dups --fail-on-increase HEAD --format terse a.rs

# [walk] submodules = true reads nested repositories in the working tree.
r=$TMP/submodule
printf '[walk]\nsubmodules = true\n' > "$r/.kimun.toml"
compare "$r" dups --format short .
compare "$r" loc --list-excluded .
rm -f "$r/.kimun.toml"

exit $status
