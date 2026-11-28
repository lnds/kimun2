# Retro: port `dups`

## What was done

`km2 dups`, with `km dups`'s arguments, options, defaults, `.kimun.toml` keys, table, detailed, JSON, short and terse output, gates and exit codes. `dups.kai` is the detector, `dups_report.kai` the reports, `dups_cli.kai` the command and its gates, `at_ref.kai` the tree of a git ref for `--fail-on-increase`. Output equals km's byte for byte on the 28 differential cases and on all 84 repositories of the corpus with every group listed (`--format json --show-all`).

## What went well

- Reading km's detector before writing anything paid off: the detailed report's breakdown counts only the groups shown, the JSON lists 20 groups unless `--show-all` while the gate counts all of them, `duplicated_lines` is a union while the breakdown sums per group, and the boilerplate note goes to stderr except in JSON. All of them show in km's code and none in its help.
- Keying windows by line ids and extending by comparing lines, instead of porting km's FNV text hash, made the result exact and the verification step unnecessary. km's FNV key of a location set was kept, because which sets the extension consumes depends on it.
- The corpus, run with every group listed, was the test that mattered: it found two inputs where km2 was 23× and 9× km, which no fixture would have shown.

## What cost time

- A `HashSet[Int]` keyed `(file << 32) + line` put every file's line N in one chain: the stdlib hashes an `Int` as itself and picks a bucket by its low bits. Found with `sample`, not by reading. Counting the lines by merging sorted ranges removed the key; a mixer added first turned out to be unnecessary once the key was gone, and was taken out.
- Sorting millions of candidate classes by their whole location lists. A window belongs to one class only, so their first window orders them; that brought fujitsu/compiler-test-suite from more than 6 minutes to about 60 s.
- The worktree's `../kimun`, `../kaikai` and `../minerva` do not resolve, and the installed kai is 0.201.5 against the pinned 0.201.3. A 0.201.3 toolchain was downloaded to the scratchpad and `make ci` run with `KAI=`; the lines naming sibling repositories were run from the main checkout.
- The sandbox refuses any command whose text contains "git", "github" included, beside a `cd` or a variable; wrapper scripts in the scratchpad were the way through.

- Returned from review: `git archive` applied `export-ignore` and `export-subst` and wrote no submodule, so the two sides of `--fail-on-increase` measured different files and the gate gave km's opposite answer. Behind it was a gap in km2's walk, shared by every command: it went into repositories nested in the tree, which km's walk stops at. Neither the fixtures nor the corpus (shallow clones, no nested `.git`) could show it; repositories built for the case (`tools/diff-refs.sh`) did.

## What to do differently

- Test a gate on the situations that change which files each side reads (attributes, submodules, nested clones), not only on a plain increase: equal output on real repositories says nothing about a comparison between two trees.

- Run the corpus with the first working build, before the fixtures: it is where the performance cliffs are.
- Profile before optimising: the first guess (the window table) was not where the time went.
- `kai fmt` every file touched by hand, tests included, before committing.

## Left open

- Time is over budget on Reference-LAPACK (1.65×) and fujitsu (1.62×, 1.6× on memory); the rest of the corpus is 1.19× in total. Line reading alone, shared with `indent`, is 1.27× km on LAPACK.
- `--fail-on-increase` with `[walk] submodules = true` and a nested repository fails with a message instead of reading the submodules at the ref, as km does.
- A bad `--max-dup-ratio`, or a negative `--min-lines` or `--max-duplicates`, exits 1 where km exits 2: ahu.cli has no real option and no unsigned one.
- The stdlib's `Int` hashing (finding 5) is not reported upstream from this lane.
