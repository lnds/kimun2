# km2

Code metrics over syntax trees: the successor of [km (Kimün)](https://github.com/lnds/kimun), written in [kaikai](https://github.com/lnds/kaikai) and parsing with [tree-sitter](https://tree-sitter.github.io/).

> **Experimental.** km2 is a work in progress: commands are missing, and output may change between versions. It is also a testing ground for kaikai, a young language that is still evolving. For everyday use and CI, use [`km`](https://github.com/lnds/kimun), which remains maintained.

km2 aims to be a drop-in replacement for `km`: the same commands, flags, output formats, JSON schema and `.kimun.toml`, with better measurements wherever a syntax tree sees what a lexical reader cannot. Until it reaches parity, `km` remains the tool to use.

Status: `loc`, `indent`, `dups`, `churn`, `age`, `authors`, `knowledge` and `tc` are ported, with every flag and format of their `km` counterparts. `cycom`, `cogcom`, `hal`, `mi`, `miv`, `smells` and `score` are ported for Rust, Elixir and Kaikai, which km2 parses; `km cycom`, `km cogcom`, `km hal`, `km mi`, `km miv`, `km smells` and `km score` also measure some thirty other languages, which km2 leaves out until it vendors their grammars. `report` is ported too: its lines, duplication and indentation cover every language, and its Halstead, cyclomatic and Maintainability Index sections those three. So is `hotspots`: every language by indentation, its default, and those three with `--complexity cycom` or `cogcom`. The other commands are not implemented yet.

`score` grades a project on the files it parses alone: in a repository that mixes languages the grade is that of its Rust, Elixir and Kaikai code, and in one with none of them there is nothing to grade, so `--fail-below` and `--fail-if-worse` pass with a note. Keep those gates on `km` for the other languages.

## Building

Requires the latest release of kaikai and of `km` (`make toolchain` prints the versions it finds), `jq` for the quality gate, and `git` for `loc --by-author`, `dups --fail-on-increase`, `churn`, `age`, `authors`, `knowledge`, `tc`, `hotspots`, `smells --since-ref`, `score --trend` and `score diff`.

```sh
make build   # ./km2
make test
make ci      # format, lint, build, tests, quality gate with km and km2, differential tests against km
make diff-km-slow  # differential tests too slow for ci: `authors .` on this repository, vendored parsers included
make corpus  # the language corpus: fetch and compare with km (network, several GB)
make diff-matrix CASES=score  # the differential cases of one command
make score-files DIR=src FILTERS="--include-ext kai"  # `score` file by file against km, each difference traced to its metric
make report-files DIR=src FILTERS="--include-ext kai"  # `report` file by file against km, each difference traced to its command
make hotspots-files DIR=.  # `hotspots` file by file against km, each difference traced to its command
make knowledge-files DIR=../kimun  # `knowledge` file by file and author by author against km, on a repository with its history
make bench DIR=src ARGS="score --include-ext kai"  # time and memory of a command against km
```

The language corpus, `tests/corpus/repos.tsv`, lists two real repositories per language, each pinned by commit. `tools/corpus.sh` clones them into `~/.cache/km2-corpus` (`$KM2_CORPUS`), compares `loc` on each with km, and with `files OWNER/REPO` narrows a difference down to the file.

## km vs km2

Every value km2 reports differently from `km` because it measures better, and why. Each is pinned by a fixture in `fixtures/<command>/differ`; `fixtures/<command>/same` holds what both report alike.

| Command | Field | km | km2 | Reason |
|---|---|---|---|---|
| `cycom` | `complexity` | a branch for the `\|\|` of a closure without parameters (`\|\| 0`) and for `&&` in a reference pattern or type (`\|&&b\|`, `&&str`) | none | Neither is a decision: the tree tells a closure and a reference from a boolean operator. |
| `cycom` | `functions` | a function for each `fn` written inside a `macro_rules!` body | none; the macro's body counts in `<file>` | A macro body is a template, not a function of the file. |
| `cycom` | `functions`, `complexity` | a branch in `<file>` for the `for` of a Rust `impl` header written below its first line (`impl<T> From<&T>` with `for Wrap<T>` under it) | none | That `for` names the type, it repeats nothing; km takes it for a loop unless `impl` is on its line. |
| `cycom` | `functions`, `complexity` | the body of a function whose signature or head spans lines (Rust bounds and `where`, a kaikai `= match f(` with its arguments below) counted in `<file>` | counted in the function | The tree gives the function's extent whatever its layout. |
| `cycom` | `complexity` | no branch for the arms of a `match` in a function written on one line | its arms | km skips an arrow that follows `fn` on its line, a rule for Elixir's anonymous functions. |
| `cycom` | `complexity` | a branch for a keyword in the text of an Elixir sigil that interpolates (`~s\|path for #{x}\|`) | none | A sigil's text is a literal; only what it interpolates runs. |
| `cycom` | `name` | `r` for a function named with a raw identifier (`r#async`) | `r#async` | The name as written. |
| `cycom` | `name` | an Elixir name without its `?` or `!` (`valid`) | `valid?` | The name as written. |
| `cycom` | `complexity` | no branch for code interpolated in an Elixir string (`"#{a \|\| b}"`) | its branches | Interpolated code runs. Documentation (`@doc`, `@moduledoc`, `@typedoc`) still counts nothing. |
| `cycom` | `complexity` | an Elixir clause whose last pattern is `_` (`:exit, _ ->`) taken for a catch-all | a branch | Only a clause of the single pattern `_` matches anything. |
| `cycom` | `functions` | a kaikai `extern` declaration over several lines as a function, and the one-line functions after it missed | the functions with a body | An `extern` has no body. |
| `cogcom` | `functions`, `name`, `complexity` | the functions, names and sigil text of `km cycom` | those of km2's `cycom` | `cogcom` reads its functions from the `cycom` query: the `cycom` rows above on functions, names and sigils apply alike. |
| `cogcom` | `complexity` | a boolean operator for `&&` in a reference pattern or type (`\|&&b\|`, `&&str`), and for `\|\|` separating the repetitions of a macro's matcher (`$($f:ident)\|\|*`) | none | A reference is no boolean operator, as for `cycom`, and a matcher is no code; a separator in the transcriber, which expands to a sequence (`$(c)&&*`), counts. |
| `cogcom` | `functions`, `complexity` | an increment in `<file>` for the `for` of a Rust `impl` header written below its first line | none | As for `cycom`: it is no loop. |
| `cogcom` | `complexity` | the block after a match guard one level deeper, or the next arm's block when the guarded arm has none (`Some(v) if v > 0 => v,`), in Rust and Kaikai | the arm's nesting | A guard is a condition of its arm and opens no block; km takes the next brace it reads for the guard's. |
| `cogcom` | `complexity` | no nesting for the block of a `match`, `if` or loop written inside parentheses (`.map(\|c\| match c {`) | one level | km nests a keyword's block only outside parentheses, to skip the braces of a pattern; the tree tells a block from a pattern. |
| `cogcom` | `complexity` | no nesting for the block of a Rust closure without parameters (`\|\| {`) or with a return type (`\|x\| -> T {`) | one level, as for every closure whose body is a block | km reads a closure from a bar right before the brace. |
| `cogcom` | `complexity` | the braces of a pattern taken for the block of its loop (`for Point { x, y } in ps {`), whose block then nests nothing | the block nests | The tree tells a pattern's braces from a block. |
| `cogcom` | `complexity` | a new sequence of boolean operators after every comma, also inside an operand (`a && f(x, y) && b`: 2); one sequence through a closure (`a && v.all(\|x\| x && b)`: 1) | one sequence per expression (1); an expression inside an operand is its own (2) | A sequence is one expression's run of operators; the tree gives the expression, whatever commas its operands hold. |
| `cogcom` | `complexity` | no nesting for a Kaikai function body written after `=` (`= match x {`, `= handle {`) | one level, as in a body written in braces | km takes the first brace of a function for its body. |
| `cogcom` | `complexity` | no nesting for Elixir code inside an open bracket (a `fn` or `do` block passed in a call's parentheses, `Enum.map(xs, fn x ->`), nor for a `fn` written on one line | one level for each `fn` and `do` block | km reads a line inside brackets at the nesting of the line that opened them; an anonymous function nests its body, as km's rule for Elixir says, wherever it is written. |
| `cogcom` | `complexity` | an Elixir guard on a line of its own counted (`when a and b`), and a body on the head's line not (`def f(x), do: a and b`) | nothing in a head on any line; a `do:` body counts | km skips the first line of a declaration; the tree gives the head and the body. |
| `cogcom` | `complexity` | a boolean operator in Elixir's bitwise `&&&` | none | `&&&` is bitwise and. |
| `cogcom` | `complexity` | no increment for code interpolated in an Elixir string (`"#{a \|\| b}"`) | its increments | Interpolated code runs, as for `cycom`. |
| `hal` | `*_operators` | one `>>` where nested generics close (`Box<dyn Error>>`) | two `>` | Each `>` closes a generic; neither shifts. |
| `hal` | `*_operators` | one `&&` in a reference type or pattern (`&&str`, `\|&&c\|`) and one `\|\|` for the bars of a closure without parameters | two `&`, two `\|` | Neither is a boolean operator: the tree tells a reference and a closure from one. |
| `hal` | `*_operators`, `*_operands` | a real split at its point or sign (Rust `0.5`, `1e-6`, Kaikai and Elixir `1.0e3`: two operands and an operator) | one operand | A real is one literal. |
| `hal` | `*_operands` | the `b` of a byte literal (`b'('`, `b"x"`) | none, as for any string or character | The prefix belongs to the literal. |
| `hal` | `*_operators`, `*_operands` | a raw identifier read as `r`, `#` and a keyword (`r#as`) | one operand | The name as written. |
| `hal` | `*_operators`, `*_operands` | `macro_rules!` as an operand and `!`; a macro's `$self` as nothing | nothing for `macro_rules!`, as for `fn`; `$self` an operand | `macro_rules!` declares a macro; `$self` is a macro variable, not `self`. |
| `hal` | `*_operators`, `*_operands` | nothing for code interpolated in a Kaikai or Elixir string (`"#{n + 1}"`) | its operators and operands | Interpolated code runs, as for `cycom`. |
| `hal` | `*_operators` | two operators for each Kaikai opener written as one token: a selective import, a map, a set (`.{`, `%{`, `%[`) | one | The language writes each as one token. |
| `hal` | `*_operators`, `*_operands` | nothing for a Kaikai attribute other than `#[doc]` (`#[inline]`), read as a comment | its operators and operands | An attribute is code; `#` opens a comment only when no `[` follows. A `#[doc]` stays out, as documentation. |
| `hal` | `*_operators`, `*_operands` | a Kaikai handler's `initially`, `finally` and `return` as operands; a value named `unit` as nothing | `initially`, `finally` and `return` operators, as `handle` and `with` are; `unit` an operand | They direct the flow of a handler; a name is an operand whatever it reads as. |
| `hal` | `*_operands` | the Kaikai declaration keywords km's list lacks (`theory`, `kind`, `builtin`, `over`, `opaque`, `default`) as operands | nothing, as for `type` and `effect` | They declare, they do not compute. The first four are the stdlib's own; the fixture pins `opaque` and `default`. |
| `hal` | `*_operators`, `*_operands` | an Elixir atom, keyword key or dotted alias split at its `:` or `.` (`:ok`, `size:`, `Shop.Cart`), and `do:`/`else:` counted as the `do`/`else` operators | one operand each | Each is one literal: an atom, which a keyword key and an alias also are. |
| `hal` | `*_operators`, `*_operands` | an Elixir name ending in `!` read as the name and the `!` operator (`fetch!`); one ending in `?` without it | one operand, the name as written | The name as written, as for `cycom`. |
| `hal` | `*_operators`, `*_operands` | an Elixir sigil's delimiters and letter (`~r/a+b/i`, `~w(x y)`) | nothing, as for a string; what it interpolates counts | A sigil is a literal. |
| `hal` | `*_operators`, `*_operands` | Elixir's `not in` as two operators; a `not` called as a function (`Kernel.not(x)`) as the operator; `...` as an operator | `not in` one operator; that `not` and `...` operands | `not in` is one operator; the other two are names. |
| `mi` | `halstead_volume`, `cyclomatic_complexity`, `mi_score`, `level` | the index of km's own volume and complexity | the index of km2's | `mi` has no difference of its own: it differs where a `hal` or `cycom` row above changes a file's volume or complexity, and its code lines are km's. |
| `miv` | `halstead_volume`, `cyclomatic_complexity`, `mi_woc`, `mi_score`, `level` | the index of km's own volume and complexity | the index of km2's | `miv` has no difference of its own either: it differs where a `hal` or `cycom` row above changes a file's volume or complexity. Its code lines and comment lines are km's, and so are `comment_percent` and `mi_cw`. |
| `dups` | exit code of `--fail-on-increase` with `--submodules` or `[walk] submodules = true`, when the working tree holds a nested repository or the ref records a submodule under the path analyzed or containing it | the gate, reading each submodule at the commit the ref records (left out on both sides, with a warning, when it is not checked out) | `error: --fail-on-increase does not read submodules at a ref yet`, exit 1 | km2 does not read submodules at a ref yet; refusing keeps it from comparing different files. Pinned in `tools/diff-refs.sh`: a submodule present, removed, not checked out, containing the path analyzed, and under a directory named `:dir`. With `submodules = false`, the default, both stop at nested repositories on both sides and agree. |
| `smells` | `long_function`, `long_parameter_list` | the functions and names of `km cycom` | those of km2's `cycom` | `smells` finds a function as `cycom` does: the `cycom` rows above apply alike on a `fn` in a `macro_rules!` body, on names (`valid?`, `fetch!`) and on a Kaikai `extern` declaration over several lines, which km reads as a function that holds the one-line functions after it. `smells` also reads an `extern` with a body, as km does. |
| `smells` | `long_function` | the lines of a signature or head that spans lines counted with the body (Rust, Kaikai, Elixir) | the code lines between the line that opens the body and the line that closes it | A signature is no body: a function of 3 lines declared over 4 has 3 lines. |
| `smells` | `long_function` | a Kaikai body after `=` one line short unless a brace closes it on a line of its own: its last line taken off as a closing brace when that line holds code (the last stage of a pipeline, `\|> list.take(2)`; a body of one line counts none), and a line taken off besides the closing one when a parenthesis or bracket alone on its line closes the body at the declaration's indentation (`= g(` ... `)`) | the lines after the one with `=`, up to the function's last line; the last line is left out only when it holds nothing but closing brackets | km takes two lines off every function, the signature and a closing brace, and ends a body after `=` where the indentation returns; the tree gives the function's extent, and a line with code on it is a line of the body. |
| `smells` | `long_function`, `long_parameter_list` | a Rust function ended where a pattern among its parameters closes its braces (`&Size {` ... `}: &Size,`), and its parameters not counted | its whole body, and its parameters | The tree tells a pattern's braces from a body, as for `cogcom`. |
| `smells` | `long_parameter_list` | no parameter for a list that spans lines after a restricted visibility (`pub(crate) fn f(`, Kaikai's `pub(pkg) fn f(`) | its parameters | km takes the parentheses of `pub(crate)`, closed on the first line, for the parameter list. |
| `smells` | `long_parameter_list` | for a Kaikai function with type parameters (`fn f[t](...)`), the parentheses of `pub(pkg)` (1 parameter) or of a call to a function of the same name in its body (`fn take[t](xs: [t], n: Int, from: Int) = list.take(...)`: 2) | its parameters | km looks for the list right after the name, past `<...>` but not `[...]`; the tree gives the parameter list. |
| `smells` | `long_parameter_list` | for an Elixir function declared without parentheses (`def change do`), the arguments of the first call in its body | none | The tree gives the head, which has no parameters. |
| `smells` | `magic_number`, `long_function`, `long_parameter_list` | the numbers in the text of an Elixir sigil that interpolates (`~r/<h([3-6])>#{x}/`), none after one on its line (`~s(#{v})) + 88`), and no function after a sigil that holds a quote (`~s\|"#{v}\|`) | none in the sigil; the number and the functions after it | A sigil's text is a literal, as for `cycom`; km reads the `#` of what it interpolates as the start of a comment and the quote in it as the start of a string. |
| `smells` | `magic_number`, `long_function`, `long_parameter_list` | a number in a string inside an interpolation (`"#{f("2.5")}"`); none after a string that interpolates a string that interpolates (`"a #{f("b #{x} c")} d"`); and after such a string no function in Elixir, and in Kaikai the functions after it counted in the one that holds it when it leaves braces open (a function of 1 line read as 46 in `lnds/kaikai`) | no number in the inner string; the number and the functions after the outer one | Code a string interpolates may hold any string, whose text is a literal too; km takes the inner quote for the end of the outer string. |
| `smells` | `magic_number` | the digit of an Elixir character (`?7`), and none after `?#` on its line | none for the digit; the number after `?#` | A character is no number, and `?#` opens no comment. |
| `smells` | `magic_number` | none after the quote of a Rust lifetime on its line (`&'static str) -> u32 { wait(250) }`), and none on a line that writes `'static` twice, read as a `static` declaration | the number | The quote of a lifetime opens no literal. |
| `smells` | `magic_number` | none in a Kaikai attribute on a code line (`#[retry(3, 250)]`) | the number | An attribute is code, as for `hal`; km reads `#` as the start of a comment. |
| `score` | `Cognitive Complexity`, a file's `score` and `issues`, the project's `score` and `grade` | the score of km's own highest complexity | that of km2's | `score` has no scale of its own: it differs where a `cogcom` row above changes the highest complexity of a file. |
| `score` | `Halstead Effort`; with `--experimental`, `Maintainability Index` | the score of km's own effort and volume | that of km2's | The same, for the `hal` rows above. |
| `score` | with `--model legacy`, `Cyclomatic Complexity` and `Maintainability Index` | the score of km's own complexity and index | that of km2's | The same, for the `cycom` and `miv` rows above. |
| `score` | `files_analyzed`, `total_loc` and every score that depends on them, `Duplication` included | the files of some thirty more languages | the Rust, Elixir and Kaikai files alone | km2 grades what it parses. It is no better measure of a repository that mixes languages: see [how far a grade moves](#how-far-a-grade-moves). |
| `score` | `--trend` and `score diff` with `--submodules` or `[walk] submodules = true`, under the conditions of the `dups` row above | the comparison, reading each submodule at the commit the ref records | `error: --trend does not read submodules at a ref yet`, exit 1 | As for `dups --fail-on-increase`. Pinned in `tools/diff-score.sh`. |
| `report` | `halstead`, `mi_visual_studio`, `mi_verifysoft` | the measures of `km hal` and the indexes of its volume | those of km2 | `report` lists what `hal`, `mi` and `miv` measure: the `hal` rows above apply alike. |
| `report` | `cyclomatic`, `mi_visual_studio`, `mi_verifysoft` | the measures of `km cycom` and the indexes of its complexity | those of km2 | The same, for the `cycom` rows above. |
| `report` | `mi_score`, `level` of a Rust file with inline tests | the index over all the code and comment lines of the file, its tests included, though the volume and the complexity leave them out (64.6 where `km mi` says 78.5) | the index of `mi` and `miv`, without the tests; with `--include-tests` both agree | The index reads the same code for its three inputs. km's `report` disagrees with its own `mi` and `miv`; km2's does not. |
| `report` | `total_count`, `entries` of `halstead`, `cyclomatic`, `mi_visual_studio`, `mi_verifysoft` | the files of some thirty more languages | the Rust, Elixir and Kaikai files alone | km2 lists what it parses. The lines, the duplication and the indentation cover every language, as in km. |
| `report` | `path` of a file analyzed on its own outside a git repository | empty | the file's name | A row names its file. |
| `knowledge` | every field, when the path analyzed is a file | no files, after a warning that `file.rs/` is not a tree | the ownership of the file | km asks git for the file as if it were a directory. Pinned in `tools/diff-knowledge.sh`. |
| `hotspots` | `complexity`, `score` with `--complexity cycom` | the total of `km cycom` | that of km2's `cycom` | `hotspots` has no scale of its own: the `cycom` rows above apply alike, and the order of the files follows. |
| `hotspots` | `complexity`, `score` with `--complexity cogcom` | the total of `km cogcom` | that of km2's `cogcom` | The same, for the `cogcom` rows above. |
| `hotspots` | the files listed with `--complexity cycom` or `cogcom` | those of some thirty more languages too | the Rust, Elixir and Kaikai files alone | km2 lists what it parses. By indentation, the default, it covers every language, as km does. |
| `hotspots` | `path` of a file analyzed on its own | a slash after its name (`src/main.rs/`) | the file's path (`src/main.rs`) | A row names its file. |

### How far a grade moves

`score` in km and km2, default model, on the files both grade. Every file whose score differs was traced to its highest cognitive complexity or its Halstead effort (`make score-files`); indentation, file size and duplication are equal everywhere.

| Repository | Files | km | km2 | Same score | Moved over 1 point | Most |
|---|--:|---|---|--:|--:|--:|
| `lnds/kimun` `src` (Rust) | 265 | 91.95 A | 92.13 A | 69 | 13 | 3.4 |
| `rust-lang/cargo` `src` (Rust) | 253 | 70.12 C | 70.25 C | 91 | 16 | 4.0 |
| `bevyengine/bevy` `crates` (Rust) | 1,311 | 74.04 C+ | 74.12 C+ | 526 | 115 | 37.0 |
| `phoenixframework/phoenix` `lib` (Elixir) | 73 | 91.37 A | 91.70 A | 23 | 24 | 7.7 |
| `plausible/analytics` `lib` (Elixir) | 536 | 95.68 A+ | 96.27 A+ | 304 | 104 | 7.0 |
| `hexpm/hexpm` `lib` (Elixir) | 511 | 92.63 A | 92.61 A | 268 | 99 | 11.0 |
| `lnds/kaikai` `stdlib` (Kaikai) | 95 | 86.38 B+ | 85.49 B+ | 55 | 12 | 10.2 |
| km2's own `src` (Kaikai) | 100 | 93.95 A+ | 92.94 A | 14 | 39 | 5.8 |

A project's score moves by about one point at most, up in Rust and Elixir for the most part and down in Kaikai, and a project near a threshold changes its grade: km2's own source is an A+ for km and an A for km2. A single file can move by several grades: the 37 points are `bevy_ecs/src/entity/unique_slice.rs`, where km counts 45 in `<file>`, 43 of them the `for` of an `impl` header over several lines, and km2 none of those, and `query/filter.rs` beside it loses 25 because the functions of a `macro_rules!` body count as one, in `<file>`. A gate that holds files or a project to a fixed grade should be set again from km2's own numbers, and both sides of `--trend` measured with the same tool, as they always are.

A repository that mixes languages moves by more, because km2 leaves files out: the whole of `plausible/analytics` is 94.0 A+ over 1,191 files in km and 96.2 A+ over 962 in km2.

## Known gaps

Where km2 does not yet behave as `km`, because kaikai or ahu lacks something it needs. Each gap is reported upstream and closes when the release that fixes it is out.

| Behaviour | km | km2 | Upstream |
|---|---|---|---|
| `churn`, `age`, `hotspots`: a rename near the 50% similarity threshold | followed as libgit2 scores similarity | followed as `git log -M` scores it | km2 reads history through the `git` program; kaikai has no libgit2 binding. On `lnds/kaikai`, 5 of 879 files differ. |
| `churn`, `hotspots`: a renamed file when the commits around the rename share one commit time | the commits before the rename counted or not, from one repository to the next | always counted | libgit2's time sort leaves those commits in no set order, so km may meet the older ones before the rename. |
| `authors`: `last_active` of an author whose commits share one commit time | an older commit's author date (seen in `lnds/kimun` and `phoenixframework/phoenix`, one author each) | the newest commit's author date | libgit2's time sort leaves commits with the same commit time in no set order, so km may meet an older one first. |
| `smells --since-ref` with a ref that does not resolve (`HEAD^!`, `a..b`, `@{u}` without an upstream), or one given apart from its option and starting with `-` (`--since-ref -x`) | libgit2's reason (`failed to parse revision specifier - Invalid pattern ...`), exit 1; for `--since-ref -x`, clap's usage error, exit 2 | `revspec '...' not found`, exit 1, in every one of these cases | km2 reads the repository through the `git` program: the exit code is km's and the reason is not. ahu.cli takes `-x` for the option's value, where clap takes it for an option; `--since-ref=-x` exits 1 in both. |
| `score --gate-scope changed`: a file renamed near the 50% similarity threshold | paired with its old path as libgit2 scores similarity | paired as `git diff -M` scores it | As for `churn`: the file may be taken for a new one, which has no score to drop from, or the other way around. |
| `score --trend`, `score diff`, `dups --fail-on-increase`: a tracked file matched by a pattern with a slash (`/build`) of the global excludes file | read on neither side | read at the ref only | Not reported yet: `ahu.ignore` does not take where the global patterns are anchored; those of `.gitignore` and `.git/info/exclude` apply on both sides. |
| An unknown element in a comma-separated `--kind` (`code,nope`) | `error: ...`, exit 2 | `error: ...`, exit 1 | kaikailang-org/ahu#45 |
