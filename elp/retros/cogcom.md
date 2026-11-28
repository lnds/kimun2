# Retro: port `cogcom`

## What was done

`km2 cogcom`, cognitive complexity per file and per function, for Rust, Elixir and Kaikai, with `km cogcom`'s arguments, options, formats (`gitlab` included), JSON schema and exit codes. Each file is parsed once for the `cycom` query, which gives the functions, and a new `cogcom` query per grammar, which gives increments, nesting and boolean sequences. The walk of functions (`function_walk.kai`) and the complexity reports (`complexity_report.kai`) are now shared with `cycom`.

## What went well

- Probing `km` with small files before writing any query paid off: each language's rules (a Kaikai `else if` is two increments, Rust nests only a closure whose body is a block, km's Elixir rule nests a `fn` but its bracket continuation does not) were settled from evidence, not from reading 2,800 lines of Rust.
- Reusing the `cycom` captures for the functions kept the query free of duplicated patterns and made every function difference of `cycom` apply alike, by construction.
- The dups gate forced the shared walk and reports before review, and an archive of HEAD built in the scratchpad proved the refactor changes nothing: `cycom` and `mi` JSON were identical on five repositories.

## What cost time

- Twice a pattern of the form `([a b] child)` was read as "a parent that is a or b"; in tree-sitter it is a group of siblings, and it matched nothing. Child patterns are also ordered: `(binary_expression operator: x (operand))` never matches a left operand.
- The first queries were three times km's time on Elixir. tree-sitter matches a field against alternatives of anonymous tokens, and patterns that nest one expression inside another, slowly on that grammar. The CLI (`tree-sitter query --paths`, a dylib built from the vendored `parser.c`) made each formulation measurable in seconds without rebuilding km2.
- The worktree's `../kimun` does not resolve, `authors .` blames the vendored parsers for over ten minutes, and the toolchain is 0.201.5 against a pin of 0.201.3, as the `miv` lane found.

## What to do differently

- Time a new query with the tree-sitter CLI against the language's existing query before wiring it into km2.
- Probe macro arguments and bodies early in Rust: they are tokens, and there the tree offers nothing better than km's lexical reading.

## Left open

- Time is over budget on `phoenix/lib` (1.97×) and on km2's own source (1.59×); memory is 1.2× to 1.8×, as for `cycom`, `hal` and `mi`.
- `defp unquote(name)()` is a function for km and none for km2's `cycom` query; `cogcom` inherits it (finding filed).
- An ahu.cli choice error prints a different text from clap's (finding filed).
