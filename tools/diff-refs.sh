#!/usr/bin/env bash
# Differential tests that need git history: builds small repositories in a
# temporary directory, one per situation, and compares km and km2 on them,
# output and exit code. Covers what `dups --fail-on-increase` must measure
# alike at the ref and in the working tree: files under `export-ignore`,
# `export-subst`, end-of-line attributes, a submodule, a repository cloned
# inside the tree, a PATH that is a file, `[walk] submodules = true`, and a
# smudge filter configured outside the tree.
#
#   tools/diff-refs.sh [KM2]
#
# Exit status: 0 when every case matches, 1 otherwise.
set -u

. "$(dirname "$0")/diff-refs-lib.sh"

BODY='fn process() {
    let x = read();
    let y = transform(x);
    write(y);
    log("done");
    cleanup();
}'

# A repository at $1 with one copy of the block in lib/a.rs and other code.
base() {
  mkdir -p "$1/lib"
  git_q init -q "$1"
  printf '%s\n' "$BODY" > "$1/lib/a.rs"
  printf 'fn other() {\n    let a = 1;\n}\n' > "$1/lib/b.rs"
}

REFUSED="error: --fail-on-increase does not read submodules at a ref yet: run it without --submodules and with [walk] submodules = false"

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

# [walk] submodules = true: km reads each submodule at the ref; km2 refuses
# the gate when the working tree holds one or the ref records one.
o=$TMP/mostly-unique
mkdir -p "$o"; git_q init -q "$o"
printf '%s\n' "$BODY" > "$o/one.rs"
for i in $(seq 1 40); do printf 'fn u%d() -> u32 { %d }\n' "$i" "$i"; done > "$o/two.rs"
commit "$o" sub
r=$TMP/reads-submodules
base "$r"; printf '%s\n' "$BODY" > "$r/lib/c.rs"
printf '[walk]\nsubmodules = true\n' > "$r/.kimun.toml"
git_q -C "$r" submodule add -q "$o" sub
commit "$r" one
git_q clone -q "$r" "$TMP/fresh-clone"
differ "$r" "dups dup:21.9% lines:14 groups:1
exit 0" "dups dup:21.9% lines:14 groups:1
$REFUSED
exit 1" dups --format short --fail-on-increase HEAD
differ "$TMP/fresh-clone" "dups dup:41.2% lines:7 groups:1
warning: submodule sub is left out on both sides: it is not checked out (git submodule update --init sub)
exit 0" "dups dup:41.2% lines:7 groups:1
$REFUSED
exit 1" dups --format short --fail-on-increase HEAD
git_q -C "$r" rm -q sub; commit "$r" two
differ "$r" "dups dup:41.2% lines:7 groups:1
error: quality gate failed: duplication increased from 21.88% to 41.18% vs HEAD~1
exit 1" "dups dup:41.2% lines:7 groups:1
$REFUSED
exit 1" dups --format short --fail-on-increase HEAD~1

# A ref whose submodule contains the path analyzed: `lib` was a submodule,
# then removed, then a directory of the tree's own; and a submodule under
# a directory named `:dir`, which a pathspec would read as magic.
for reads in true false; do
  r=$TMP/contains-$reads
  mkdir -p "$r/src"; git_q init -q "$r"
  printf '%s\n' "$BODY" > "$r/src/a.rs"
  printf '[walk]\nsubmodules = %s\n' "$reads" > "$r/.kimun.toml"
  git_q -C "$r" submodule add -q "$o" lib; commit "$r" one
  git_q -C "$r" rm -q lib; commit "$r" two
  mkdir -p "$r/lib/deep"
  printf '%s\n' "$BODY" > "$r/lib/deep/x.rs"; printf '%s\n' "$BODY" > "$r/lib/deep/y.rs"
  commit "$r" three
  git_q clone -q "$r" "$TMP/contains-$reads-clone"
  c=$TMP/colon-$reads
  mkdir -p "$c/:dir/own"; git_q init -q "$c"
  printf '%s\n' "$BODY" > "$c/:dir/own/a.rs"; printf '%s\n' "$BODY" > "$c/:dir/own/b.rs"
  printf '[walk]\nsubmodules = %s\n' "$reads" > "$c/.kimun.toml"
  git_q -C "$c" submodule add -q "$o" ":dir/lib"; commit "$c" one
  git_q -C "$c" rm -q ":dir/lib"; commit "$c" two
done
compare "$TMP/contains-false-clone" dups --format short --fail-on-increase HEAD~2 lib/deep
compare "$TMP/contains-false" dups --format short --fail-on-increase HEAD~2 lib/deep
compare "$TMP/colon-false" dups --format short --fail-on-increase HEAD~1 ./:dir
differ "$TMP/contains-true-clone" "dups dup:50.0% lines:7 groups:1
error: the path analyzed lies in submodule lib, which HEAD~2 cannot read: it was moved or removed since, and git keeps no repository for it
exit 1" "dups dup:50.0% lines:7 groups:1
$REFUSED
exit 1" dups --format short --fail-on-increase HEAD~2 lib/deep
differ "$TMP/contains-true" "dups dup:50.0% lines:7 groups:1
warning: <ref>/lib/deep: IO error for operation on <ref>/lib/deep: No such file or directory (os error 2)
error: quality gate failed: duplication increased from 0.00% to 50.00% vs HEAD~2
exit 1" "dups dup:50.0% lines:7 groups:1
$REFUSED
exit 1" dups --format short --fail-on-increase HEAD~2 lib/deep
differ "$TMP/colon-true" "dups dup:50.0% lines:7 groups:1
error: quality gate failed: duplication increased from 22.95% to 50.00% vs HEAD~1
exit 1" "dups dup:50.0% lines:7 groups:1
$REFUSED
exit 1" dups --format short --fail-on-increase HEAD~1 ./:dir

# A smudge filter assigned outside the tree, in `.git/info/attributes` or in
# the file `core.attributesFile` names: the ref is measured as stored, the
# filter never runs, and the real increase fails the gate as in km.
f=$TMP/smudge-filter.sh
printf '#!/bin/sh\ncat > /dev/null\ntouch "$1"\ncat "$2"\n' > "$f"; chmod +x "$f"
for where in info global; do
  for reads in true false; do
    r=$TMP/smudge-$where-$reads
    base "$r"; commit "$r" one
    printf '%s\n' "$BODY" > "$r/lib/c.rs"
    printf '[walk]\nsubmodules = %s\n' "$reads" > "$r/.kimun.toml"
    commit "$r" two
    git_q -C "$r" config filter.dup.smudge "$f $r.ran $r/lib/a.rs"
    if [ "$where" = info ]; then
      printf '*.rs filter=dup\n' > "$r/.git/info/attributes"
    else
      printf '*.rs filter=dup\n' > "$r.attributes"
      git_q -C "$r" config core.attributesFile "$r.attributes"
    fi
    compare "$r" dups --format short --fail-on-increase HEAD~1
    if [ -e "$r.ran" ]; then
      echo "RAN   [$(basename "$r")] a local smudge filter ran"
      status=1
    fi
  done
done

# [walk] submodules = true reads nested repositories in the working tree.
r=$TMP/submodule
printf '[walk]\nsubmodules = true\n' > "$r/.kimun.toml"
compare "$r" dups --format short .
compare "$r" loc --list-excluded .
rm -f "$r/.kimun.toml"

# --submodules has the effect of [walk] submodules = true, on every family.
r=$TMP/submodule
compare "$r" dups --submodules --format short .
compare "$r" loc --submodules --list-excluded .
compare "$r" cycom --submodules --format json .
compare "$r" churn --submodules --format json .
differ "$r" "dups dup:58.3% lines:14 groups:1
error: quality gate failed: duplication increased from 41.18% to 58.33% vs HEAD~1
exit 1" "dups dup:58.3% lines:14 groups:1
$REFUSED
exit 1" dups --submodules --fail-on-increase HEAD~1 --format short .

# Lines blamed on several authors, and when each was last active. Every
# commit has a time of its own: km takes any of an author's commits that
# share one, so this repository's history, rebased here and there, is
# compared without dates (tests/diff/git.args).
r=$TMP/authors
mkdir -p "$r"; git_q init -q "$r"
wrote() { # author, day of the month, file, lines
  for i in $(seq 1 "$4"); do printf 'fn %s_%d_%d() {}\n' "$1" "$2" "$i"; done >> "$r/$3"
  printf '// %s wrote this\n\n' "$1" >> "$r/$3"
  git_q -C "$r" add -A
  GIT_AUTHOR_DATE="2026-03-$2T10:00:00Z" GIT_COMMITTER_DATE="2026-04-$2T10:00:00Z" \
    git_q -C "$r" -c user.name="$1" -c user.email="$1@example.com" commit -qm "$1 $2"
}
wrote ana 10 a.rs 4
wrote bruno 11 b.rs 7
wrote ana 12 b.rs 2
wrote carla 13 a.rs 9
wrote bruno 14 c.rs 1
compare "$r" authors
compare "$r" authors --format json
compare "$r" authors --format terse
compare "$r" loc --by-author
compare "$r" loc --by-author --format json

exit $status
