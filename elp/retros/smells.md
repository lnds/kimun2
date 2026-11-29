# Retro: port `smells`

## What was done

`km2 smells`, the code smells of a file, for Rust, Elixir and Kaikai, with `km smells`'s arguments, options, formats (`github`, `codeclimate`, `gitlab`), JSON schema, `[smells]` in `.kimun.toml` and exit codes, over a walk, the files of `--files` or those changed since `--since-ref`. A `smells` query per grammar gives the functions, their parameters, the extent of their bodies, and what is a literal or a comment on a code line; debt markers, magic numbers and commented-out code are read line by line, as km reads them. A negative count (`--top=-1`) is now a usage error for every command, as in km.

## What went well

- Taking literals and comments from the tree, instead of porting km's reader of code text (some 400 lines of Rust over its lexer), left the lexical rules a plain port of three small files. The first build already agreed with km smell for smell on km2's own source (264 of 264) and on the kaikai stdlib (824 of 824).
- Comparing the two tools smell by smell on six repositories, with the differences paired by function and counted by how much they differ, turned some 1,800 differing lines into six causes, each then written as a fixture. It also showed one error of this port (a quoted atom read as a number) that no fixture would have asked about.
- A small probe test that prints the captures of a query over a file settled each grammar's shape in one run per language, before any module was written.

## What cost time

- The first version was 2.5× km on Rust. Most of it was one function: the search for a magic number called three functions for every byte of every code line. Timing the command with one stage switched off at a time found it in three builds; a guess would have blamed the query.
- On the Elixir grammar, a pattern that captures two anonymous tokens of a block (`"do" @open "end" @close`) cost five times what capturing the block does, and one pattern with quantified captures was slower than three patterns.
- `kai fmt` and `kai lint` read the Kaikai fixtures too: a fixture has to be a valid program, names in scope included, and the formatter rewrites it (grouped parameters became one per name), which moved the lines the tests pin.
- The worktree's `../kimun` does not resolve, `authors .` blames the vendored parsers for over ten minutes, and the toolchain is 0.201.5 against a pin of 0.201.3, as the lanes before found.

## What the review found

An independent review of the first delivery found what the comparison on real repositories had not:

- A Kaikai body after `=` was closed only by a bracket that was a direct child of the body's node, so `= g(` ... `)` counted its closing line. The pattern was written from the two shapes at hand (`= match x {`, a pipeline) and never tried on a call. The rule now reads the function's last byte, at any depth.
- `--since-ref` read git's list of names by lines (a name with a quote is quoted even with `core.quotePath=false`), took any object for a ref, and refused a path that is a file. Each was a case km handles and nobody had tried.
- An exported `extern "C" fn` was no function, and what a quoted atom interpolates was read as code. A sweep of some hundred literal forms, one per line and each followed by a number, found the second and three more places where km is the one that misreads.
- The benchmark record explained the time and not the memory.

The lesson is the same in each: the differences were explained from what the corpus happened to hold, and a rule was taken as right once the corpus agreed. A sweep of generated shapes, one per line, costs minutes and asks the questions a corpus does not.

A second review found that two of those fixes were wrong in turn:

- Reading the function's last byte closed every body that ends in `)`, `]` or `}`, so a pipeline ending in a call lost its last line and a one-line body counted none: the same numbers as km, which is wrong there. The fix was tried on the shape that prompted it and not on its neighbours. A body is now closed only when its last line holds nothing but closing brackets.
- Asking git for `<text>^{commit}` broke the refs whose text cannot take a suffix (`:/message`), and a leading `^` or `^{object}` was accepted where km refuses it. The ref is now resolved first and the commit asked of its id.
- Four differences seen in the comparison had no row or fixture: a number in a string inside an interpolation, Kaikai functions counted in the one before them, type parameters in brackets, one-line functions after an `extern`.

A fix deserves the sweep a new rule does: the shapes next to the one reported, compared against the previous commit as well as against km. And agreeing with km is no evidence where km is the one that is wrong.

## What to do differently

- Time a new command against `km` as soon as its output matches, before the fixtures and the documentation, and switch stages off to find the cost before reading code for it.
- Before calling a rule done, generate its shapes (every body form, every literal form, every kind of ref) one per line and compare both tools on them; do not rely on a corpus to contain them.
- Write Kaikai fixtures as programs that compile from the start, and run `kai fmt` on them before pinning line numbers.

## Left open

- Time is over budget on every input (1.53× to 2.43×) and memory on four of six (1.51× to 1.88×). Both come with the parse and the line classification, shared with other commands (findings filed).
- `cycom` and `cogcom` do not read an exported `extern "C" fn` as a function (lnds/kimun2#41); `smells` does.
- A file with a syntax error is read as tree-sitter recovers it: after an unterminated string, km and km2 may disagree on the lines that follow.
- A path given to `--files` is shown from the repository's root when it lies below it, with `.` and `..` resolved but symbolic links not followed, where km resolves them.
- The messages of usage errors are ahu.cli's, not clap's, and the reason git gives for a ref that does not parse is not libgit2's (exit codes match).
- Counts other than `--top`, `--max-lines` and `--max-params` (`--min-complexity` and the like) still take a negative value (finding filed).
