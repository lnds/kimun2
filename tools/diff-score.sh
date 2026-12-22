#!/usr/bin/env bash
# Differential tests of `score` against a git ref: `--trend`, `score diff`
# and the gates, on small repositories built in a temporary directory, km
# and km2 compared on output and exit code. The code is that of
# fixtures/score/same, which both measure alike.
#
#   tools/diff-score.sh [KM2]
#
# Exit status: 0 when every case matches, 1 otherwise.
set -u

SAME=$(cd "$(dirname "$0")/../fixtures/score/same" && pwd)
. "$(dirname "$0")/diff-refs-lib.sh"

# A repository at $1 with healthy code, a nested function and a document.
base() {
  mkdir -p "$1/lib"
  git_q init -q "$1"
  cp "$SAME/billing/statements/yearly_totals.rs" "$1/lib/yearly.rs"
  cp "$SAME/shop.ex" "$1/shop.ex"
  cp "$SAME/tangle.rs" "$1/tangle.rs"
  printf '# Notes\n' > "$1/README.md"
  commit "$1" one
}

# Healthy functions, $1 of them, to append to a file.
healthy() { for i in $(seq 1 "$1"); do printf 'pub fn u%d(a: u32) -> u32 {\n    a + %d\n}\n' "$i" "$i"; done; }

# Nothing changed: every format, the bare --trend and both spellings.
r=$TMP/unchanged
base "$r"
compare "$r" score diff
compare "$r" score diff --format json
compare "$r" score diff --format short --git-ref HEAD
compare "$r" score diff --format terse lib
compare "$r" score diff --model legacy
compare "$r" score diff --bottom 1 --min-lines 3 --format json
compare "$r" score --trend
compare "$r" score --trend --format short
compare "$r" score lib --trend --format json
compare "$r" score --trend=HEAD --model cogcom-0.35 --format json
compare "$r" score --trend HEAD --format github
compare "$r" score lib diff --format short
compare "$r" score --trend --fail-if-worse --fail-below F-- --format terse
compare "$r" score --trend --fail-below A++ --format terse
compare "$r" score --trend --fail-below Z
compare "$r" score --trend nope
compare "$r" score diff --git-ref 'HEAD^{tree}'
compare "$r/lib" score --trend --fail-if-worse --gate-scope changed yearly.rs
compare "$r/lib" score yearly.rs
compare "$r/lib" score diff ../shop.ex --format json

# Healthy code deleted: the project's score drops, no changed file does.
r=$TMP/healthy-deleted
base "$r"; healthy 20 > "$r/lib/many.rs"; commit "$r" two
healthy 2 > "$r/lib/many.rs"
compare "$r" score --trend --fail-if-worse
compare "$r" score --trend --fail-if-worse --gate-tolerance 1.0 --format short
compare "$r" score --trend --fail-if-worse --gate-tolerance 0.00001 --format short
compare "$r" score --trend --fail-if-worse --gate-tolerance 1e2 --format short
compare "$r" score --trend --fail-if-worse --gate-scope changed
compare "$r" score --trend HEAD~1 --fail-if-worse --format terse
rm "$r/lib/many.rs"
compare "$r" score --trend --fail-if-worse --gate-scope changed --format json

# Files that got worse: modified, staged, committed, renamed without git
# knowing, renamed and changed, new, and with a name git would quote.
r=$TMP/worse
base "$r"; healthy 3 > "$r/lib/a.rs"; healthy 9 | tail -12 > "$r/lib/with space.rs"; commit "$r" two
cat "$SAME/tangle.rs" >> "$r/lib/a.rs"
compare "$r" score --trend --fail-if-worse --gate-scope changed
compare "$r" score --trend --fail-if-worse --gate-scope changed --format json lib
compare "$r" score --trend --fail-if-worse --gate-scope changed --gate-tolerance 90 --format terse
git_q -C "$r" add -A
compare "$r" score --trend --fail-if-worse --gate-scope changed --format json
git_q -C "$r" commit -qm three
compare "$r" score --trend HEAD~1 --fail-if-worse --gate-scope changed
mv "$r/lib/a.rs" "$r/lib/moved.rs"
cat "$SAME/tangle.rs" >> "$r/lib/with space.rs"
mv "$r/lib/yearly.rs" "$r/ñandú \"1\".rs"; printf '// moved\n' >> "$r/ñandú \"1\".rs"
healthy 4 > "$r/new.rs"
compare "$r" score --trend --fail-if-worse --gate-scope changed
compare "$r" score --trend --fail-if-worse --gate-scope changed --format json
compare "$r/lib" score --trend --fail-if-worse --gate-scope changed
compare "$r" score
before=$(git -C "$r" status --porcelain; git -C "$r" count-objects)
(cd "$r" && "$KM2" score --trend --fail-if-worse --gate-scope changed > /dev/null 2>&1)
if [ "$before" == "$(git -C "$r" status --porcelain; git -C "$r" count-objects)" ]; then
  echo "SAME  [worse] the index and the objects of the repository are left alone"
else
  echo "WROTE [worse] the gate changed the repository"
  status=1
fi

# Duplicated lines that grow fail the changed gate, also where the ref had
# no code.
r=$TMP/copied
base "$r"; cp "$r/lib/yearly.rs" "$r/lib/copy.rs"
compare "$r" score --trend --fail-if-worse --gate-scope changed
r=$TMP/first-code
mkdir -p "$r"; git_q init -q "$r"; printf '# Notes\n' > "$r/README.md"; commit "$r" one
compare "$r" score --trend --fail-if-worse --fail-below A
compare "$r" score --trend --fail-if-worse --gate-scope changed --format short
cp "$SAME/tangle.rs" "$r/a.rs"
compare "$r" score --trend --fail-if-worse --fail-below A
compare "$r" score --trend --fail-below A --format json README.md
cp "$r/a.rs" "$r/b.rs"
compare "$r" score --trend --fail-if-worse --gate-scope changed

# All the code deleted: nothing is left to hold to a gate.
r=$TMP/all-deleted
base "$r"; rm -r "$r/lib" "$r/shop.ex" "$r/tangle.rs"
compare "$r" score --trend --fail-if-worse --fail-below A++
compare "$r" score --trend --fail-if-worse --fail-below A++ --gate-scope changed --format short
compare "$r" score diff --format json

# A tracked file that an ignore rule matches is read on neither side, and
# on both with --no-gitignore; `.ignore` holds either way.
for rule in gitignore exclude; do
  r=$TMP/tracked-ignored-$rule
  base "$r"; mkdir "$r/gen" "$r/kept"
  healthy 20 > "$r/gen/out.rs"; healthy 5 > "$r/kept/k.rs"; printf 'kept/\n' > "$r/.ignore"
  commit "$r" two
  if [ "$rule" = gitignore ]; then
    printf 'gen/\n' > "$r/.gitignore"; commit "$r" three
  else
    mkdir -p "$r/.git/info"; printf 'gen/\n' > "$r/.git/info/exclude"
  fi
  compare "$r" score --trend --fail-if-worse
  compare "$r" score --trend --fail-if-worse --no-gitignore --format json
  compare "$r" score --no-gitignore --format short lib
  compare "$r" score --no-gitignore --list-excluded
  compare "$r" dups --fail-on-increase HEAD --format short
  compare "$r" loc --no-gitignore --format json
  printf '[walk]\ngitignore = false\n' > "$r/.kimun.toml"
  compare "$r" score --trend --fail-if-worse --format short
  compare "$r" loc --format json
done

# [score] in .kimun.toml: the model, and a gate that only --trend reads.
r=$TMP/configured
base "$r"
printf '[score]\nmodel = "legacy"\nfail_below = "A++"\n' > "$r/.kimun.toml"
compare "$r" score
compare "$r" score --trend --format short
compare "$r" score --trend --fail-below F-- --model cogcom --format short
compare "$r" score diff --format short
printf '[score]\nfail_below = "Z"\n' > "$r/.kimun.toml"
compare "$r" score
compare "$r" score diff --format short
printf '[score]\nmodel = "other"\n[dups]\nmin_lines = 3\n' > "$r/.kimun.toml"
compare "$r" score --format json
rm "$r/.kimun.toml"

# A repository cloned inside the tree is read on neither side.
r=$TMP/nested-clone
base "$r"; git_q clone -q "$TMP/unchanged" "$r/vendored"
compare "$r" score --trend --fail-if-worse --gate-scope changed

# Submodules: left out on both sides by default; km2 does not read them at
# a ref yet and says so.
r=$TMP/submodule
base "$r"; git_q -C "$r" submodule add -q "$TMP/unchanged" sub; commit "$r" two
compare "$r" score --trend --fail-if-worse
compare "$r" score --submodules --format short
WHERE="does not read submodules at a ref yet: run it without --submodules and with [walk] submodules = false"
differ "$r" "+0.00
exit 0" "error: --trend $WHERE
exit 1" score --trend --fail-if-worse --submodules --format terse
differ "$r" "+0.00
exit 0" "error: score diff $WHERE
exit 1" score diff --submodules --format terse

# Code of which nothing can be read is an error; some of it, a warning.
r=$TMP/unreadable
base "$r"; chmod 000 "$r/tangle.rs"
if ! cat "$r/tangle.rs" > /dev/null 2>&1; then
  compare "$r" score --format short
  compare "$r" score --format short tangle.rs
fi
chmod 644 "$r/tangle.rs"

# Outside a repository there is no ref.
mkdir -p "$TMP/no-repository"; cp "$SAME/tangle.rs" "$TMP/no-repository/"
compare "$TMP/no-repository" score --format json
compare "$TMP/no-repository" score --trend

# Badges: what is said of them, and the files.
r=$TMP/badge
base "$r"
for badge in badge.svg badge.json lib/badge.JSON none/badge.svg; do
  for target in . tangle.rs README.md; do
    compare "$r" score --badge "$badge" --format terse "$target"
    a=$(cd "$r" && km score --badge "$badge" "$target" > /dev/null 2>&1; cat "$badge" 2>&1)
    b=$(cd "$r" && "$KM2" score --badge "$badge" "$target" > /dev/null 2>&1; cat "$badge" 2>&1)
    if [ "$a" != "$b" ]; then
      echo "DIFF  [badge] $badge of $target"
      status=1
    fi
  done
done

# What a score inherits from the metrics km2 reads better, one input at a
# time (fixtures/score/differ), and a language km2 has no grammar for.
mkdir -p "$TMP/inherited"; cp "$SAME/../differ"/* "$TMP/inherited/"
r=$TMP/inherited
differ "$r" "score s:78.3 g:B- files:1 loc:20 cognitive:53.0 duplication:100.0 indentation:58.4 halstead:100.0 file:100.0
exit 0" "score s:81.2 g:B files:1 loc:20 cognitive:62.0 duplication:100.0 indentation:58.4 halstead:100.0 file:100.0
exit 0" score --format short cognitive.rs
differ "$r" "score s:97.8 g:A++ files:1 loc:9 cognitive:100.0 duplication:100.0 indentation:100.0 halstead:89.4 file:100.0
exit 0" "score s:100.0 g:A++ files:1 loc:9 cognitive:100.0 duplication:100.0 indentation:100.0 halstead:100.0 file:100.0
exit 0" score --format short effort.rs
differ "$r" "score s:99.9 g:A++ files:1 loc:9 cognitive:100.0 duplication:100.0 indentation:100.0 maintainability:99.7 file:100.0
baseline s:97.8 g:A++
exit 0" "score s:100.0 g:A++ files:1 loc:9 cognitive:100.0 duplication:100.0 indentation:100.0 maintainability:99.8 file:100.0
baseline s:100.0 g:A++
exit 0" score --experimental --format short effort.rs
differ "$r" "score s:98.8 g:A++ files:1 loc:3 maintainability:100.0 cyclomatic:94.0 duplication:100.0 indentation:100.0 halstead:100.0 file:100.0
exit 0" "score s:100.0 g:A++ files:1 loc:3 maintainability:100.0 cyclomatic:100.0 duplication:100.0 indentation:100.0 halstead:100.0 file:100.0
exit 0" score --model legacy --format short decisions.rs
differ "$r" "score s:100.0 g:A++ files:1 loc:2 cognitive:100.0 duplication:100.0 indentation:100.0 halstead:100.0 file:100.0
exit 0" "score s:- g:- files:0 loc:0 cognitive:- duplication:- indentation:- halstead:- file:-
exit 0" score --format short unparsed.py

# Usage errors exit with 2, a bad grade with 1.
r=$TMP/unchanged
exits "$r" 2 score --fail-if-worse
exits "$r" 2 score --fail-below B
exits "$r" 2 score --trend --gate-tolerance 1
exits "$r" 2 score --trend --gate-scope changed
exits "$r" 2 score --trend --fail-if-worse --gate-tolerance=-1
exits "$r" 2 score --trend --fail-if-worse --gate-tolerance x
exits "$r" 2 score --trend --fail-if-worse --gate-scope other
exits "$r" 2 score --experimental --model legacy
exits "$r" 2 score --experimental --trend
exits "$r" 2 score --badge b.svg --trend
exits "$r" 2 score --badge b.svg --experimental
exits "$r" 2 score --model other
exits "$r" 2 score --bottom=-1
exits "$r" 2 score --min-lines=-1
exits "$r" 2 dups --min-lines=-1
exits "$r" 2 dups --max-duplicates=-1
exits "$r" 2 score --nope diff
exits "$r" 2 score diff --trend
exits "$r" 2 score diff --fail-below B
exits "$r" 2 score lib shop.ex
exits "$r" 1 score --trend --fail-below E
exits "$r" 0 score --help
exits "$r" 0 score diff --help
exits "$r" 0 score help diff

exit $status
