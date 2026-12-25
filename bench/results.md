# Benchmarks: km vs km2

Measured with `bench/compare.sh`: median wall time of 10 runs after 2 warm-ups, and peak RSS from `/usr/bin/time -l`. `km` runs with `--include-tests` (and `--include-ext` where the input holds other languages), because km2 counts every file so far.

Machine: Apple M3 Max, 16 cores. km 0.49.0. km2 0.1.0, single-threaded. Inputs: `kimun/src` at `ebba255` (Rust, 416 files, 2.7 MB), the kaikai 0.196.3 stdlib (96 files), and kaikai 0.196.3 `stdlib`, `examples`, `tests` and `stage2` (6,255 files, 5,847 distinct, intentional syntax errors included).

## `knowledge`, and `authors` with it: several files blamed at once, on kaikai 0.210.2 (in budget)

`make bench` (median of 10 warm runs after 2 warm-ups, peak RSS of one run from `/usr/bin/time -l`), one input after another. Machine: Apple M3 Max, 16 cores. km 0.54.0. Inputs, with their history: `lnds/kimun` at `f9db45b` (274 files), `lnds/tree-sitter` at `8c9cb10` (237 files, 216 contributors), `lnds/minerva` at `e71a58c` (120 files).

| Command | Input | km ms | km2 ms | time | km MB | km2 MB | RSS |
|---|---|--:|--:|--:|--:|--:|--:|
| `knowledge` | kimun | 1,351 | 1,733 | 1.28× | 37.7 | 37.4 | 0.99× |
| `knowledge` | minerva | 479 | 491 | 1.03× | 14.8 | 14.7 | 0.99× |
| `knowledge --no-copies` | tree-sitter | 1,592 | 1,881 | 1.18× | 39.4 | 39.4 | 1.00× |
| `authors --include-ext rs` | kimun | 1,158 | 1,308 | 1.13× | 37.5 | 37.7 | 1.01× |

Nearly all of the time is `git blame`'s, one process per file. `authors` and `loc --by-author` ran them one after another; the three commands now share `src/km2/blame.kai`. `authors --format short` on kimun, before and after:

| | km ms | km2 ms | time |
|---|--:|--:|--:|
| one file at a time, `--line-porcelain` | 1,512 | 13,821 | 9.14× |
| 12 files at once, `--incremental` | 2,035 | 2,485 | 1.22× |

- **Files at once.** Twelve workers, each taking the next file when it is done with one, so that a slow file holds back no other. km runs one per core, 16 here.
- **`--incremental`** gives an entry per run of lines and describes a commit once, where `--line-porcelain` repeats the commit and the text for every line.
- **Memory.** Keeping the runs of every file until the end took 77.5 MB on tree-sitter; adding them up by author in the worker, 67.0 MB; reading git's output as it arrives instead of whole, 39.4 MB.
- **A large file** still costs what git takes to blame it, and no file is split: the vendored `parser.c` of this repository sets the time of `authors .` in km and km2 alike. `knowledge --no-copies`, or `[blame] copies = false`, leaves out the search for copied lines.

## `hotspots`, the history and one complexity per file, on kaikai 0.210.2 (out of budget on small inputs, on `cogcom` and on a vendored parser)

`make bench` (median of 10 warm runs after 2 warm-ups, peak RSS of one run from `/usr/bin/time -l`), one input after another on a machine under heavy load (load average 70 to 120), so a time is good to some 20% and a ratio near the budget says little. Machine: Apple M3 Max, 16 cores. km 0.54.0. Inputs: this repository at `c52eebc` (61 commits that touch `src`), and from the corpus, whose clones hold one commit, `rust-lang/cargo` at `9b87fe4` (`src`), `plausible/analytics` at `e83d0ba` (`lib`, `--include-ext ex`), `lnds/kaikai` at `055c7e96d` (`stdlib`, `--include-ext kai`). Bold: over the 1.5× budget. RSS leaves out the `git` program km2 runs, whose memory is its own.

| `--complexity` | Input | km ms | km2 ms | time | km MB | km2 MB | RSS |
|---|---|--:|--:|--:|--:|--:|--:|
| `indent` | km2 | 382 | 1185 | **3.10×** | 75.8 | 149.4 | **1.97×** |
| `indent` | km2, without `vendor` | 128 | 181 | 1.42× | 13.6 | 11.3 | 0.83× |
| `indent` | cargo/src | 147 | 214 | 1.46× | 17.5 | 16.8 | 0.96× |
| `indent` | plausible/lib | 128 | 180 | 1.41× | 16.2 | 15.0 | 0.93× |
| `indent` | kaikai stdlib | 73 | 139 | **1.92×** | 22.0 | 27.2 | 1.24× |
| `cycom` | km2, without `vendor` | 157 | 291 | **1.85×** | 13.8 | 20.7 | 1.50× |
| `cycom` | cargo/src | 417 | 482 | 1.16× | 18.7 | 29.5 | **1.58×** |
| `cycom` | plausible/lib | 340 | 422 | 1.24× | 16.5 | 21.4 | 1.30× |
| `cogcom` | cargo/src | 377 | 551 | 1.46× | 18.3 | 31.4 | **1.72×** |
| `cogcom` | plausible/lib | 292 | 602 | **2.06×** | 16.7 | 22.1 | 1.32× |

- **km2 with `vendor`** is `indent` itself: `indent .` alone takes 1142 ms against km's 381 (3.00×) and 146.3 MB against 73.7, in the same session. The input holds the generated parsers of the grammars, one of them with a total indentation of 392,083, and `structural_depths` keeps a list of the lines and their depths.
- **Small inputs** pay for running `git` twice and, with `cycom` and `cogcom`, for compiling the queries. `churn .` is 169 ms against 112 (1.50×).
- **`cycom` and `cogcom`** cost what those commands cost, recorded below, with the history read before; a file without commits in the window is not parsed.

## `report`, one read and one parse per file for every section, on kaikai 0.210.1 (time in budget; out of budget on Elixir and Kaikai memory)

`make bench` (median of 10 warm runs after 2 warm-ups, peak RSS of one run from `/usr/bin/time -l`), `report --include-ext rs`, `ex` or `kai` for both and `report` alone on django, one input after another on a machine under load (load average 16 when the last one ended). Machine: Apple M3 Max, 16 cores. km 0.54.0. Inputs, from the corpus: `rust-lang/cargo` at `9b87fe4` (`src`), `phoenixframework/phoenix` at `37d3421` (`lib`), `plausible/analytics` at `e83d0ba` (`lib`), `lnds/kaikai` at `055c7e96d` (`stdlib`), `django/django` at `29d2c0b` (`django`). `kimun/src`, the usual Rust input, was not at hand. Bold: over the 1.5× budget.

| Input | km ms | km2 ms | time | km MB | km2 MB | RSS |
|---|--:|--:|--:|--:|--:|--:|
| cargo/src | 499 | 587 | 1.18× | 37.0 | 54.8 | 1.48× |
| phoenix/lib | 97 | 131 | 1.36× | 15.8 | 26.3 | **1.66×** |
| plausible/lib | 378 | 433 | 1.15× | 27.0 | 47.9 | **1.77×** |
| kaikai stdlib | 91 | 129 | 1.42× | 16.0 | 24.5 | **1.53×** |
| django | 978 | 599 | 0.61× | 60.1 | 75.9 | 1.26× |

- **Memory** is that of `score`: two workers each holding a parse, and the code lines of the whole tree for the search of duplicates. The rows of the sections are kept without the functions of each file.
- **django** is not a like-for-like time: km2 has no grammar for Python, so it counts lines, duplicates and indentation there, and km computes the other four sections too.

## `score` over tree-sitter, Rust, Elixir and Kaikai, on kaikai 0.210.0 (out of budget on small inputs and on Elixir memory)

`bench/compare.sh` through `make bench` (median of 10 warm runs after 2 warm-ups, peak RSS of one run from `/usr/bin/time -l`), `score --include-ext rs`, `ex` or `kai` for both, load average 4 to 5. Machine: Apple M3 Max, 16 cores. km 0.54.0. Inputs: `lnds/kimun` at `f9db45b` (`src`, 265 files), `rust-lang/cargo` at `9b87fe4` (`src`, 253), `phoenixframework/phoenix` at `37d3421` (`lib`, 73), `plausible/analytics` at `e83d0ba` (`lib`, 536), the kaikai stdlib at `055c7e96d` (95). Bold: over the 1.5× budget.

| Input | km ms | km2 ms | time | km MB | km2 MB | RSS |
|---|--:|--:|--:|--:|--:|--:|
| kimun/src | 376 | 543 | 1.44× | 22.6 | 34.0 | 1.50× |
| cargo/src | 726 | 942 | 1.30× | 36.5 | 53.8 | 1.47× |
| phoenix/lib | 122 | 191 | **1.57×** | 14.5 | 27.0 | **1.86×** |
| plausible/lib | 474 | 643 | 1.36× | 25.8 | 51.7 | **2.00×** |
| kaikai stdlib | 128 | 200 | **1.57×** | 14.9 | 23.6 | **1.58×** |

Each file is read, classified and parsed once for every metric; the default model runs three queries over the one tree (`hal`, `cycom` for the functions, `cogcom`) and does not compute the cyclomatic complexity, which only `--model legacy` and `--experimental` score. Computing it for every model cost 2% to 4% of the time (556 ms against 543 on kimun/src, 210 against 200 on the kaikai stdlib).

- **Time on phoenix/lib and the stdlib** is the fixed cost recorded below for the tree commands, compiling the queries, here three of them, on inputs that km scores in under 130 ms. It dilutes with size: 1.30× on cargo/src.
- **Memory** is that of `hal` and `cogcom`, two workers each holding a parse, plus the code lines of the whole tree, which the search for duplicates needs at once and km holds too. Peak RSS moves by several MB between runs with what the two workers parse at the same moment: plausible/lib gave 46.6 MB (1.83×) in the run before.

## The tree commands after compiling queries once, compact captures and the tree-sitter query analysis cache, on kaikai 0.204.0

Machine: Apple M3 Max, 16 cores, load average 4 to 5. km 0.53.0. km2 with two workers (the default). Time: median wall time of 11 runs after one warm-up. Memory: median peak RSS of 7 runs; a single run can peak higher when the two workers parse large files at once (up to 29 MB for `mi` and `miv` on cargo/src and plausible/lib). Inputs: `rust-lang/cargo` at `9b87fe4` (`src`, `--include-ext rs`), `phoenixframework/phoenix` at `37d3421` (`lib`, `--include-ext ex`), `plausible/analytics` at `e83d0ba` (`lib`, `--include-ext ex`), the kaikai stdlib at `0990eea3e` (`--include-ext kai`). Bold: over the 1.5× budget.

| Command | Input | km ms | km2 ms | time | km MB | km2 MB | RSS |
|---|---|--:|--:|--:|--:|--:|--:|
| `cycom` | cargo/src | 382 | 314 | 0.82× | 14.9 | 18.6 | 1.25× |
| `cycom` | phoenix/lib | 73 | 92 | 1.25× | 12.5 | 18.4 | 1.47× |
| `cycom` | plausible/lib | 273 | 264 | 0.97× | 13.0 | 21.1 | **1.63×** |
| `cycom` | kaikai stdlib | 73 | 88 | 1.20× | 12.6 | 15.5 | 1.22× |
| `hal` | cargo/src | 579 | 531 | 0.92× | 14.4 | 21.8 | **1.51×** |
| `hal` | phoenix/lib | 109 | 123 | 1.13× | 12.2 | 19.5 | **1.60×** |
| `hal` | plausible/lib | 427 | 385 | 0.90× | 12.7 | 20.8 | **1.63×** |
| `hal` | kaikai stdlib | 97 | 121 | 1.25× | 12.4 | 16.6 | 1.34× |
| `mi` | cargo/src | 815 | 643 | 0.79× | 14.9 | 21.9 | 1.47× |
| `mi` | phoenix/lib | 143 | 151 | 1.05× | 12.6 | 20.6 | **1.64×** |
| `mi` | plausible/lib | 551 | 464 | 0.84× | 13.1 | 21.2 | **1.62×** |
| `mi` | kaikai stdlib | 134 | 149 | 1.11× | 12.8 | 16.8 | 1.31× |
| `miv` | cargo/src | 804 | 641 | 0.80× | 15.2 | 22.8 | 1.50× |
| `miv` | phoenix/lib | 144 | 150 | 1.04× | 12.7 | 20.6 | **1.62×** |
| `miv` | plausible/lib | 552 | 477 | 0.86× | 13.2 | 21.6 | **1.64×** |
| `miv` | kaikai stdlib | 132 | 149 | 1.13× | 12.9 | 17.0 | 1.32× |
| `cogcom` | cargo/src | 410 | 478 | 1.17× | 15.3 | 19.2 | 1.26× |
| `cogcom` | phoenix/lib | 75 | 115 | **1.55×** | 12.6 | 19.0 | **1.51×** |
| `cogcom` | plausible/lib | 290 | 355 | 1.23× | 13.2 | 21.4 | **1.63×** |
| `cogcom` | kaikai stdlib | 85 | 119 | 1.40× | 12.6 | 16.1 | 1.27× |
| `smells` | cargo/src | 367 | 526 | 1.43× | 14.8 | 20.7 | 1.39× |
| `smells` | phoenix/lib | 69 | 126 | **1.84×** | 12.3 | 20.4 | **1.66×** |
| `smells` | plausible/lib | 244 | 397 | **1.63×** | 13.0 | 21.2 | **1.63×** |
| `smells` | kaikai stdlib | 75 | 130 | **1.72×** | 12.7 | 16.4 | 1.29× |

What changed, against the numbers measured for each command below:

- Each worker compiled every query it used, so a run compiled them twice, at once. Compiling a query costs as much memory as parsing a large file. The queries are now compiled once per run and shared: peak RSS of `hal` on cargo/src went from 29.4 MB to 21.7 MB, `mi` from 28.5 MB to 22.0 MB.
- Captures come back as a `Vec` of all-scalar spots, and `hal` counts operators and operands in one pass instead of keeping four lists.
- tree-sitter's `ts_query_new` analyses a query against the grammar's parse table, and the Elixir grammar has 6,890 states (Rust 3,825). `vendor/tree-sitter` is taken from a fork with the cache proposed in tree-sitter/tree-sitter#6112; `bench/ts-query/run.sh` measures it:

  | Query | v0.27.2 | with the cache |
  |---|--:|--:|
  | Elixir `smells.scm` | 38.6 ms | 11.3 ms |
  | Elixir `cycom.scm` | 29.6 ms | 10.5 ms |
  | Elixir `cogcom.scm` | 18.2 ms | 7.8 ms |
  | Elixir `hal.scm` | 4.5 ms | 4.8 ms |
  | Rust `cogcom.scm` | 12.8 ms | 5.7 ms |

  The captures of the four Elixir queries over 400 files of phoenix and plausible are the same with and without it.
- `smells` reads declarations and plain code lines without copying them: 7.4 s to 6.5 s of CPU on ten copies of plausible/lib.

What is still over budget, and why:

- **Fixed cost of the Elixir queries.** Even with the cache, compiling the queries a command needs takes 10 to 25 ms, and km parses nothing. On a small input (phoenix/lib, 73 files, about 70 ms in km) that alone takes `cogcom` to the edge of the budget. On inputs of real size it is diluted.
- **Memory on Elixir inputs, 1.5× to 1.66×.** Two workers each hold a parse of their own file; one worker would stay within budget and cost time. The Elixir trees are larger than Rust's for the same source.
- **`smells` time, 1.43× to 1.84×.** What it costs above `cycom` (the same walk, reads and parse) is spread over the line view and its query (about 920 ms of CPU on ten copies of plausible/lib), magic numbers (575 ms), long functions (565 ms) and comments (520 ms): three passes over the lines, each with copies of their text. Merging them is the next change.

## `smells` over tree-sitter, Rust, Elixir and Kaikai, on kaikai 0.201.5 (out of budget on time and on memory)

`bench/compare.sh` (median of 10 warm runs, peak RSS from `/usr/bin/time -l`), `km smells --include-ext rs`, `ex` or `kai` and the same for km2, on a machine under load (load average 4.0 to 5.1). km 0.53.0; km2 built with kaikai 0.201.5. Inputs as for `miv` below, except the kaikai stdlib, at `0990eea3e`, and km2's own `src` with this command in it: `lnds/kimun` at `8bb7886` (`src`), `rust-lang/cargo` at `9b87fe4` (`src`), `phoenixframework/phoenix` at `37d3421` (`lib`), `plausible/analytics` at `e83d0ba` (`lib`).

| Input | km time | km RSS | km2 time | km2 RSS | time | RSS |
|---|---|---|---|---|---|---|
| `kimun/src` | 195 ms | 13.4 MB | 325 ms | 20.5 MB | 1.66× | 1.53× |
| `cargo/src` | 360 ms | 15.2 MB | 551 ms | 22.9 MB | 1.53× | 1.51× |
| `phoenix/lib` | 68 ms | 12.5 MB | 164 ms | 23.5 MB | 2.43× | 1.88× |
| `plausible/lib` | 240 ms | 13.1 MB | 465 ms | 23.7 MB | 1.94× | 1.81× |
| kaikai stdlib | 71 ms | 12.7 MB | 140 ms | 17.5 MB | 1.97× | 1.38× |
| km2 `src` | 46 ms | 11.8 MB | 94 ms | 15.1 MB | 2.03× | 1.28× |

Time is over budget on every input. Memory is over budget on `kimun/src` (1.53×), `cargo/src` (1.51×), `phoenix/lib` (1.88×) and `plausible/lib` (1.81×), and within it on the two Kaikai inputs.

### Time

km2 pays for two readings of each file that km makes in one lexical pass: the tree, for the functions, their parameters and what is a literal or a comment, and the classification of lines, for which lines are code and which are comments. In one session of an earlier, less loaded run (`km smells` at 144 ms on `kimun/src`), on `kimun/src` and `plausible/lib`:

| km2 command | `kimun/src` | `plausible/lib` | What it reads |
|---|---|---|---|
| `loc` | 77 ms | 66 ms | lines, counted in place |
| `indent` | 140 ms | 142 ms | lines, the kind of each kept in a list |
| `cycom` | 162 ms | 210 ms | one parse, one query |
| `smells` | 236 ms | 336 ms | one parse, one query, the kind of each line, the rules |
| `km smells` | 144 ms | 178 ms | |

`cycom` alone, the parse and one query, is 1.13× and 1.18× `km smells`; the kinds of the lines, which `indent`, `mi` and `miv` read the same way, cost some 65 ms over `loc`'s count on either input. What is `smells`' own (the lines without their literals and comments, magic numbers, debt markers, commented-out code) is about 35 ms on `kimun/src`. The budget is not reachable by the rules alone: it needs the kinds of the lines to cost what `loc`'s count does, or the parse to cost less.

Two changes brought the first version down, with the same smells on kimun, cargo, bevy, hexpm, plausible and the kaikai sources:

- The search for a magic number called three functions per byte of every code line; it now skips to the next digit and reads a literal from there. `kimun/src` went from 359 ms to 237 ms.
- The body of a function was captured by its delimiters (`(do_block "do" @open "end" @close)`). On the Elixir grammar the two anonymous tokens made the pattern cost 34 ms on `plausible/lib`; capturing the block (`(do_block) @body`) and reading its first and last rows costs 7 ms. Folding the function, its parameters and its block into one pattern with quantified captures was slower than three patterns (382 ms against 346 ms).

### Memory

The excess comes with parsing, and `cycom` already has it. Peak RSS in MB, the best of three runs of each command on the same input:

| Input | `km smells` | km2 `smells` | km2 `cycom` | km2 `indent` | km2 `loc` |
|---|---|---|---|---|---|
| `kimun/src` | 13.4 | 20.3 | 18.9 | 9.6 | 8.3 |
| `cargo/src` | 14.5 | 23.0 | 20.4 | 10.2 | 8.6 |
| `phoenix/lib` | 12.4 | 23.4 | 21.1 | 8.5 | 7.8 |
| `plausible/lib` | 12.8 | 23.5 | 23.7 | 9.3 | 8.1 |
| kaikai stdlib | 12.7 | 17.3 | 16.5 | 8.5 | 7.6 |
| km2 `src` | 11.8 | 14.9 | 14.2 | 7.6 | 7.0 |

A command that reads lines only stays under km: `loc` and `indent` take 7 to 10 MB, where `km smells` takes 12 to 15. A command that parses takes 7 to 16 MB more than `loc`, whatever it then computes: `cycom`, one parse and one query, is already 1.41× `km smells` on `kimun/src` and `cargo/src` and 1.7× to 1.85× on the Elixir inputs. `smells` adds 0.7 to 2.6 MB to `cycom` (nothing on `plausible/lib`): its captures, which hold every literal and comment of a file besides its functions, and the lines of one file as read. On `cargo/src` that addition, 2.6 MB, is what takes it from 1.41× to 1.59× in this table (23.0 MB against 14.5); the run of the first table, where `km smells` took 15.2 MB and km2 22.9, gives 1.51×. On Elixir the parse alone is out of budget, as recorded for `cycom`, `hal`, `mi`, `miv` and `cogcom` below.

So the memory budget is the parse's to meet, as the time budget is. Which part of a parse holds the memory (the tree, the shim's copy of it or the captures handed to kaikai) was not measured here. `smells`' own share would be smaller if the literals and comments were masked in the shim instead of being handed to kaikai as captures; that is a change to the FFI boundary and was not made here.

## `dups`, lexical, on kaikai 0.201.3 (out of budget on time for Reference-LAPACK and fujitsu, on memory for fujitsu)

`bench/compare.sh <dir> dups --format json -- dups --format json` (median of 10 warm runs, peak RSS from `/usr/bin/time -l`), load average 3.8. km 0.53.0. Inputs: `lnds/kimun` at `8bb7886` (`src`), the kaikai stdlib at `0990eea3e`, km2's own `src`, and from the corpus `Automattic/wp-calypso` at `1c910322`, `python/cpython` at `22691a3` and `Reference-LAPACK/lapack`.

| Input | km time | km RSS | km2 time | km2 RSS | time | RSS |
|---|---|---|---|---|---|---|
| `kimun/src` | 120 ms | 23.4 MB | 174 ms | 20.7 MB | 1.45× | 0.88× |
| kaikai stdlib | 41.6 ms | 15.6 MB | 55.7 ms | 12.3 MB | 1.34× | 0.79× |
| km2 `src` | 26.4 ms | 13.2 MB | 38.9 ms | 9.7 MB | 1.47× | 0.73× |
| `wp-calypso` | 3,680 ms | 377 MB | 4,414 ms | 357 MB | 1.20× | 0.95× |
| `cpython` | 2,470 ms | 364 MB | 3,663 ms | 325 MB | 1.48× | 0.89× |
| `lapack` | 2,706 ms | 249 MB | 4,464 ms | 329 MB | 1.65× | 1.32× |

Over the whole corpus (84 repositories, `--format json --show-all`, one run each), output equals km's on all 84; km took 123.1 s and km2 147.0 s, 1.19×. Above 1.5× in that run: Reference-LAPACK 1.59× and fujitsu/compiler-test-suite 1.62× (km 38.6 s and 1.8 GB, km2 62.7 s and 2.9 GB: hundreds of thousands of windows repeated in near-identical test files).

Reading and classifying the lines is shared with `indent`, which km2 runs at 1.27× km on LAPACK; the detection costs the rest. Three changes brought it here without changing any result. Windows that hold a line found nowhere else are never hashed, since they appear once. The duplicated lines are counted by merging sorted ranges rather than through a set. The candidate classes are sorted by their first window: a window belongs to one class only, so that order is the order of their location lists. Before them, LAPACK took 81 s, 23× km: the duplicated lines were counted in a `HashSet[Int]` keyed `(file << 32) + line`, and the stdlib hashes an `Int` as itself and picks a bucket by its low bits, so every file's line N shared one chain. The range merge removed that key. Mixing the remaining keys (the window hash, km's FNV key of a location set) through a bijection changed nothing measurable: LAPACK 5.3 s with it, 5.6 s without; cpython, erlang/otp and fujitsu within a few percent. So the code does not mix them.

## `miv` over tree-sitter, Rust, Elixir and Kaikai, on kaikai 0.201.5 (out of budget on memory)

`bench/compare.sh` (median of 10 warm runs, peak RSS from `/usr/bin/time -l`), `km miv --include-ext rs`, `ex` or `kai` and the same for km2, on a machine under load (load average 7.4). km 0.53.0; km2 built with kaikai 0.201.5. Inputs as for `mi` below, except the kaikai stdlib, at `055c7e96d` (95 files): `lnds/kimun` at `8bb7886` (`src`, 261 files), `rust-lang/cargo` at `9b87fe4` (`src`, 253 files), `phoenixframework/phoenix` at `37d3421` (`lib`, 73 files), `plausible/analytics` at `e83d0ba` (`lib`, 536 files) and km2's own `src` (65 files).

| Input | km time | km RSS | km2 time | km2 RSS | time | RSS |
|---|---|---|---|---|---|---|
| `kimun/src` | 395 ms | 13.8 MB | 387 ms | 21.4 MB | 0.98× | 1.55× |
| `cargo/src` | 791 ms | 14.8 MB | 644 ms | 28.6 MB | 0.81× | 1.93× |
| `phoenix/lib` | 143 ms | 12.6 MB | 169 ms | 25.2 MB | 1.18× | 2.00× |
| `plausible/lib` | 546 ms | 13.2 MB | 480 ms | 24.7 MB | 0.88× | 1.87× |
| kaikai stdlib | 132 ms | 12.8 MB | 150 ms | 22.2 MB | 1.13× | 1.73× |
| km2 `src` | 74 ms | 12.0 MB | 94 ms | 17.1 MB | 1.27× | 1.43× |

Time is within budget; memory is not, and it is `mi`'s excess, which is `hal`'s: `miv` reads a file exactly as `mi` does, one parse and the `hal` and `cycom` captures held at once, and adds a count of the comment lines `mi` already classifies. In the same session km2 `mi` took 712 ms and 28.0 MB on `cargo/src` and 487 ms and 32.7 MB on `plausible/lib`; peak RSS moves by several MB between runs of the same command, with the two fibers that parse.

## `cogcom` over tree-sitter, Rust, Elixir and Kaikai, on kaikai 0.201.5 (out of budget on Elixir and on km2's own source)

`bench/compare.sh` (median of 10 warm runs, peak RSS from `/usr/bin/time -l`), `km cogcom --include-ext rs`, `ex` or `kai` and the same for km2, on a machine under load (load average 4.7 to 5.9). km 0.53.0. Inputs as for `hal` below: `lnds/kimun` at `8bb7886` (`src`), `rust-lang/cargo` at `9b87fe4` (`src`), `phoenixframework/phoenix` at `37d3421` (`lib`), `plausible/analytics` at `e83d0ba` (`lib`), the kaikai stdlib at `0990eea3e` and km2's own `src`. `cycom` was measured in the same session for reference.

| Input | km time | km RSS | km2 time | km2 RSS | time | RSS | km2 `cycom` time |
|---|---|---|---|---|---|---|---|
| `kimun/src` | 223 ms | 13.6 MB | 292 ms | 18.9 MB | 1.31× | 1.39× | 219 ms |
| `cargo/src` | 407 ms | 15.0 MB | 453 ms | 21.1 MB | 1.11× | 1.41× | 308 ms |
| `phoenix/lib` | 73 ms | 12.5 MB | 143 ms | 21.7 MB | 1.97× | 1.74× | 107 ms |
| `plausible/lib` | 274 ms | 13.1 MB | 362 ms | 23.7 MB | 1.32× | 1.81× | 276 ms |
| kaikai stdlib | 83 ms | 12.6 MB | 116 ms | 18.2 MB | 1.40× | 1.44× | 86 ms |
| km2 `src` | 49 ms | 11.8 MB | 78 ms | 14.2 MB | 1.59× | 1.20× | 56 ms |

Each file is parsed once and two queries run over the tree: `cycom`'s, for the functions, and `cogcom`'s. What `cogcom` adds over `cycom` is the second query; its analysis in kaikai is a few milliseconds (on `phoenix/lib`, 216 ms with the analysis and 213 ms without it, in an earlier version). Memory on Elixir is out of budget as it is for `cycom`, `hal` and `mi`.

The query was first written with a field matched against alternatives of anonymous tokens (`operator: ["and" "or" "&&" "||"]`) and with patterns that nest a boolean expression inside another to tell an operand from a separate sequence. In tree-sitter both are expensive on the Elixir grammar: on `phoenix/lib` the command took 216 ms (2.97×), 95 ms of it in the query. Reading the operator with a wildcard and a predicate (`operator: _ @operator` and `#any-of?`), capturing a rescue's block and parentheses as single nodes, and telling an operand from its range (an operand shares an end with its operator's expression) brought it to 143 ms with the same counts on kimun, cargo, the kaikai stdlib and hexpm.

## `mi` over tree-sitter, Rust, Elixir and Kaikai, on kaikai 0.201.3 (out of budget on memory)

`bench/compare.sh` (median of 10 warm runs, peak RSS from `/usr/bin/time -l`), `km mi --include-ext rs`, `ex` or `kai` and the same for km2, on a machine under load (load average 5.9). km 0.53.0. Inputs as for `hal` below: `lnds/kimun` at `8bb7886` (`src`, 261 files), `rust-lang/cargo` at `9b87fe4` (`src`, 253 files), `phoenixframework/phoenix` at `37d3421` (`lib`, 73 files), `plausible/analytics` at `e83d0ba` (`lib`, 536 files), the kaikai stdlib at `0990eea3e` (94 files) and km2's own `src`.

| Input | km time | km RSS | km2 time | km2 RSS | time | RSS |
|---|---|---|---|---|---|---|
| `kimun/src` | 403 ms | 13.7 MB | 387 ms | 21.5 MB | 0.96× | 1.57× |
| `cargo/src` | 808 ms | 14.7 MB | 658 ms | 30.9 MB | 0.81× | 2.10× |
| `phoenix/lib` | 145 ms | 12.7 MB | 172 ms | 25.1 MB | 1.18× | 1.98× |
| `plausible/lib` | 556 ms | 13.0 MB | 491 ms | 32.5 MB | 0.88× | 2.50× |
| kaikai stdlib | 135 ms | 12.8 MB | 150 ms | 21.7 MB | 1.11× | 1.70× |
| km2 `src` | 75 ms | 11.9 MB | 93 ms | 15.6 MB | 1.24× | 1.31× |

Time is within budget; memory is not, and it is `hal`'s excess: `mi` holds a file's `hal` captures, the long list, and its `cycom` captures at once. Each file is parsed once and both queries run over the one tree: in the same session on `cargo/src`, km2 `hal` took 544 ms (27.1 MB) and `cycom` 315 ms (20.3 MB), 859 ms apart against 658 ms for `mi`; km took 577 ms, 388 ms and 808 ms.

## `hal` over tree-sitter, Rust, Elixir and Kaikai, on kaikai 0.201.3 (out of budget on memory)

`bench/compare.sh` (median of 10 warm runs, peak RSS from `/usr/bin/time -l`), `km hal --include-ext rs`, `ex` or `kai` and the same for km2. Inputs: `lnds/kimun` at `8bb7886` (`src`, 261 files), `rust-lang/cargo` at `9b87fe4` (`src`, 253 files), `phoenixframework/phoenix` at `37d3421` (`lib`, 73 files), `plausible/analytics` at `e83d0ba` (`lib`, 536 files), the kaikai stdlib at `0990eea3e` (94 files) and km2's own `src`.

| Input | km time | km RSS | km2 time | km2 RSS | time | RSS |
|---|---|---|---|---|---|---|
| `kimun/src` | 294 ms | 13.2 MB | 342 ms | 20.7 MB | 1.16× | 1.57× |
| `cargo/src` | 586 ms | 14.7 MB | 534 ms | 28.2 MB | 0.91× | 1.92× |
| `phoenix/lib` | 109 ms | 12.3 MB | 125 ms | 24.3 MB | 1.14× | 1.98× |
| `plausible/lib` | 429 ms | 12.9 MB | 392 ms | 24.0 MB | 0.91× | 1.86× |
| kaikai stdlib | 96 ms | 12.6 MB | 124 ms | 21.0 MB | 1.29× | 1.67× |
| km2 `src` | 54 ms | 11.5 MB | 77 ms | 14.9 MB | 1.42× | 1.30× |

Time is within budget; memory is not. On the same input `cycom` is within it (`cargo/src`: km 396 ms and 15.2 MB, km2 323 ms and 20.4 MB, 1.34×), so the excess is `hal`'s own: the query captures nearly every token, and each file's captures are a list of records many times longer than `cycom`'s.

The first version sorted each file's captures by position to walk them beside the line kinds; on the kaikai stdlib that sort was 0.9 G of 2.97 G instructions retired and put time at 1.63×. The captures are now kept by looking each one's row up in an array of the code rows, in any order: 2.03 G.

## `cycom` over tree-sitter, on kaikai 0.201.0 (current, out of budget on memory)

`/usr/bin/time -l`, the median of three runs, on a machine under load (load average 6), so instructions retired are the steadier figure. `km cycom` with `--include-ext` for the languages km2 parses. Inputs: ten copies of ripgrep's crates (`rg10`, 780 Rust files), ripgrep, phoenix (Elixir) and the kaikai 0.200.2 stdlib with km2's own `src`.

km2 parses the walk in two parts, each on a fiber of its own with its own queries, at the default thread count:

| Input | km time | km RSS | km2 time | km2 RSS | time | RSS |
|---|---|---|---|---|---|---|
| `rg10` | 1.67 s | 20.2 MB | 1.56 s | 49.2 MB | 0.93× | 2.44× |
| ripgrep | 0.18 s | 18.0 MB | 0.20 s | 34.6 MB | 1.11× | 1.92× |
| phoenix | 0.10 s | 12.7 MB | 0.13 s | 21.1 MB | 1.30× | 1.66× |
| kaikai | 0.11 s | 12.7 MB | 0.10 s | 16.3 MB | 0.91× | 1.28× |

Time is within budget; memory is not. Single-threaded km2 fits the memory budget and not the time one. With two parts, memory also grows with the threads the runtime starts, though only two fibers parse: on `rg10`, 28.9 MB at `KAI_THREADS=1`, 39.4 MB at 2, 49.9 MB at 16 (the default here). A kaikai program whose two fibers only build lists gains 1.3 MB from 4 to 16 threads, so most of that growth is km2's, likely the allocator's per-thread caches that tree-sitter's allocations leave behind as fibers move between threads; not yet measured.

| `rg10`, four parts | time | RSS |
|---|---|---|
| `KAI_THREADS=1` | 2.68 s (1.71×) | 29.9 MB (1.49×) |
| `KAI_THREADS=2` | 1.69 s (1.08×) | 36.6 MB (1.82×) |
| `KAI_THREADS=4` | 1.28 s (0.82×) | 48.8 MB (2.43×) |

Where the time goes, in instructions retired on `rg10`: km's whole `cycom` is 17.1 G; tree-sitter parsing every file is 19.7 G of km2's 31.1 G, and the query adds 1.7 G. Flattening the tree only on demand saved 14% on Rust and 31% on Elixir; it is no longer done for a query. Compiling a query costs about 90 M instructions, so each fiber compiles only the queries of the grammars its part holds: with 64 parts, compiling alone took more than the parse.

## `loc` over the language corpus, on kaikai 0.199.2

`tools/corpus.sh run`, single warm runs. Output equals km's on 82 repositories. The other 2 are lnds/kaikai#3555: `trim` and `is_blank`, now Unicode-aware, read some invalid UTF-8 bytes as whitespace (a stray `0x85` as NEL, a truncated `0xE9` as TAB), so a Big5 file in helix-editor/helix and a one-byte Latin-1 JSON file in erlang/otp count lines as blank that km counts as code. WordPress and osiris, which differed through #3512, now match.

Total: km 107.4 s, km2 103.1 s, 0.96×. 55 repositories at or below km's time, 27 between 1× and 1.5×, none above; microsoft/vcpkg 1.31×.

Changes: the toolchain moves to 0.199.2 (`last_index_of` in one runtime call, `starts_with` / `ends_with` with one `memcmp`, short strings inside their cell); UTF-8 is validated over the `String` with `utf8.is_valid_string` instead of a `[Byte]` list; the content hash is the runtime's FNV-1a (`string.string_hash`) instead of a kaikai loop.

| vcpkg, median of 5 warm runs | km | km2 on 0.198.0 | km2 on 0.199.2 |
|---|---|---|---|
| `loc` | 1.01 s | 1.39 s | 1.33 s |

User CPU is still the gap on vcpkg (km2 0.86 s, km 0.44 s; system time 0.51 s and 0.58 s): freeing records, the lexer's per-step record, and field access.

| Peak RSS, `/usr/bin/time -l` | km | km2 on 0.198.0 | km2 on 0.199.2 |
|---|---|---|---|
| a 522 KB C++ header (`stage0/runtime.h` with a `namespace` line) | 11.5 MB | 36.8 MB | 8.6 MB |
| `kaikai` repository | 12.7 MB | 10.9 MB | 10.8 MB |

## `loc` over the language corpus, with ignore rules indexed by suffix (superseded)

`tools/corpus.sh run`, as below (a few repositories ran beside a microbenchmark, which slows km and km2 alike). Output equals km's on 81 repositories; the other 3 are lnds/kaikai#3512.

Total: km 109.2 s, km2 107.9 s, 0.99×. 44 repositories at or below km's time, 37 between 1× and 1.5×, none above; microsoft/vcpkg 1.37×.

The gap on vcpkg is user CPU (km2 0.89 s, km 0.44 s); system time is the same (0.45 s, 0.53 s). Three changes to the ignore matching, median of 3 warm runs:

- a path's characters are built only when a general pattern passed its literal prefilter, not on every query of a matcher holding one;
- a suffix with a dot (`*_i.c`, `*.VC.db`) is filed under the extension it requires and tested only on paths with that extension, instead of an `ends_with` per path;
- the frames above the root (its ancestors' ignore files) build a path's absolute form only when they hold rules.

| vcpkg, `--include-tests` | km2 before | km2 now | km |
|---|---|---|---|
| walk only (`--include-ext zzz`) | 0.38 s | 0.28 s | 0.12 s |
| `loc` | 1.49 s | 1.35 s | 0.98 s |

What remains is kaikai's: `dir.list_entries` is a quarter of the walk; `string.last_index_of` (lnds/kaikai#3548) and `starts_with` / `ends_with` (#3553) copy a slice per call; the lexer allocates a record per step; and the per-file line list and FNV hash are kaikai loops. Computing a path's last component once for every frame instead of once per matcher was tried and gained nothing measurable.

## Peak memory on the `kaikai` repository (superseded)

The 38 MB peak on the `kaikai` repository was one file: `stage0/runtime.h` (522 KB) took km2 to 35.9 MB on its own. Deciding whether a `.h` header is C or C++ checked that its text is valid UTF-8 first, through `utf8.is_valid(string.bytes(src))`, and `string.bytes` builds a list of one cell per byte (about 48 bytes of heap each, lnds/kaikai#3550). The check now runs only once a line only C++ writes is found; a C header never pays it.

| `/usr/bin/time -l` | km | km2 before | km2 now |
|---|---|---|---|
| `stage0/runtime.h` | 11.1 MB | 35.9 MB | 9.0 MB |
| `kaikai` repository at `0990eea3e` | 12.7 MB | 38.5 MB | 11.7 MB |
| a 396 KB C++ header | 11.0 MB | 28.4 MB | 28.4 MB |

A large C++ header still pays the list until #3550 gives a validation over the `String` itself.

## `loc` over the language corpus, with a required-literal prefilter (superseded)

`tools/corpus.sh run`, as below. Output equals km's on 81 repositories; the other 3 are lnds/kaikai#3512.

Total: km 109.9 s, km2 114.5 s, 1.04×. 35 repositories at or below km's time, 45 between 1× and 1.5×, 1 above: microsoft/vcpkg, 1.58× in that single run.

On vcpkg the gap was the walk, not the counting: `--include-ext zzz` (the walk and the ignore rules, nothing counted) took km2 0.83 s against km's 0.12 s. Two changes close most of it. A glob keeps the longest literal run every match contains and rejects a path without it through `string.contains` before backtracking; a query computes a path's last component once, instead of once per pattern through `string.last_index_of`, which the stdlib runs as a kaikai loop. Median of 3 warm runs:

| vcpkg, `--include-tests` | km2 before | km2 now | km |
|---|---|---|---|
| walk only (`--include-ext zzz`) | 0.83 s | 0.38 s | 0.12 s |
| `loc` | 1.92 s | 1.49 s | 0.98 s |

What remains of the walk is spread out: listing directories (`dir.list_entries`, about a quarter), allocation and the ignore stack. Reading only a file's first line to look for a shebang, as km does, was tried and gained nothing: the second read of those files is not a measurable cost.

## `loc` over the language corpus, after the glob strategies (superseded)

`tools/corpus.sh run` over the 84 repositories of `tests/corpus/repos.tsv` (`loc --include-tests --format json`, one warm run each, a rough guide). Output equals km's on 81; the other 3 are lnds/kaikai#3512.

Total: km 108.6 s, km2 117.6 s, 1.08×. 27 repositories at or below km's time, 49 between 1× and 1.5×, 5 above: microsoft/vcpkg 1.98×, felangel/bloc 1.65×, flame-engine/flame 1.64×, files-community/Files 1.54×, ghostty-org/ghostty 1.52×.

The glob matcher used to dominate repositories with long `.gitignore` files. It now picks a strategy per pattern when it compiles it (literal, base name, suffix, prefix, a pattern within the last component, general), converts a path to characters once per query and only when a general pattern needs it, and the ignore matcher looks whole-path, base-name and extension rules up in maps. Median of 5 warm runs, `--include-tests`:

| Repository | km | km2 before | km2 now |
|---|---|---|---|
| microsoft/vcpkg | 992 ms | 5,750 ms (5.80×) | 1,867 ms (1.88×) |
| files-community/Files | 278 ms | 1,899 ms (6.82×) | 436 ms (1.57×) |
| microsoft/vscode-dev-containers | 201 ms | 1,009 ms (5.01×) | 259 ms (1.28×) |
| dotnet/fsharp | 2,041 ms | 6,899 ms (3.38×) | 2,118 ms (1.04×) |
| metabase/metabase | 5,802 ms | 17,053 ms (2.94×) | 6,001 ms (1.03×) |

What remained on vcpkg is in the section above.

## `loc`, complete, on kaikai 0.198.0 (superseded)

kaikai 0.198.0 and ahu 0.5.0. Inputs: `kimun` at `ef36c30`, `kaikai` at `0990eea3e`, `minerva` at `e71a58c`. Same session, median of 10 runs after 2 warm-ups; peak RSS from `/usr/bin/time -l`. "km2 before" is the 0.197.0 source built with 0.198.0; "km2 now" adds the canonical root and the registry as a plain `const`.

| Input | km time | km2 before | km2 now | ratio | km RSS | km2 RSS |
|---|---|---|---|---|---|---|
| `kimun/src` | 82.1 ms | 117.8 ms | 117.8 ms | 1.43× | 12.5 MB | 7.4 MB |
| `kimun/src`, `--include-tests` | 106.0 ms | 104.7 ms | 106.0 ms | 1.00× | 11.0 MB | 6.8 MB |
| kaikai stdlib | 32.2 ms | 31.7 ms | 33.5 ms | 1.04× | 10.9 MB | 6.6 MB |
| `minerva` | 45.9 ms | 52.6 ms | 50.8 ms | 1.11× | 11.5 MB | 7.8 MB |
| `kaikai` repository | 698.1 ms | 918.8 ms | 919.8 ms | 1.32× | 12.4 MB | 38.0 MB |
| `kimun` repository | 97.3 ms | 130.6 ms | 128.0 ms | 1.32× | 12.5 MB | 8.0 MB |

Within the 1.5× time budget on every input, and below km's memory on all but the `kaikai` repository, whose 38 MB peak (3.1×) is the one number out of budget. The gain is the compiler's: the same source went from 2.0×–2.5× on 0.197.0 to 1.0×–1.4× on 0.198.0, with field reads by slot (lnds/kaikai#3504), scalar-replaced records and unboxed `Int` fields (#3505, #3506), `Option` on the native backend (#3507), `math.bits` as instructions (#3522) and a computed `const` evaluated once (#3524). Dropping the registry's per-entry thunk, a concession to #3524 and #3525, costs nothing measurable now.

## `loc`, complete, on kaikai 0.197.0 (superseded)

kaikai 0.197.0 and ahu 0.4.0. The walk now prunes: it reads each directory with `dir.list_entries` (lnds/kaikai#3511) and does not open a directory that `.gitignore`, `.git`, `--exclude-dir` or test exclusion leaves out. Output is km's on every case of `tests/diff/loc.args`, as before.

| Input | km time | km2 time | ratio | km RSS | km2 RSS |
|---|---|---|---|---|---|
| `kimun/src` | 59.8 ms | 137.3 ms | 2.3× | 12.0 MB | 9.0 MB |
| `kimun/src`, `--include-tests` | 78.0 ms | 157.8 ms | 2.0× | 11.1 MB | 10.5 MB |
| kaikai stdlib | 23.5 ms | 45.0 ms | 1.9× | 10.9 MB | 6.9 MB |
| `minerva` | 32.0 ms | 71.7 ms | 2.2× | 11.4 MB | 11.1 MB |
| `kaikai` repository | 513.3 ms | 1,259.2 ms | 2.5× | 12.5 MB | 51.5 MB |
| `kimun` repository | 73.6 ms | 152.9 ms | 2.1× | 12.4 MB | 9.6 MB |

Where the change comes from, same session, median of 10 runs (3 for the old walk on `kimun`):

| Input | km2 before, 0.196.3 | km2 before, 0.197.0 | km2 now, 0.197.0 |
|---|---|---|---|
| `kimun/src` | 157.0 ms | 140.5 ms | 137.9 ms |
| kaikai stdlib | 45.1 ms | 46.2 ms | 44.2 ms |
| `minerva` | 83.5 ms | 78.8 ms | 72.1 ms |
| `kaikai` repository | 1,673.5 ms | 1,599.5 ms | 1,260.8 ms |
| `kimun` repository | 3,381.1 ms | 3,254.3 ms | 155.2 ms |

The compiler and stdlib of 0.197.0 (lnds/kaikai#3508's `string.lines` work, #3509) give 3% to 10%; the pruning walk gives the rest: 21× on the `kimun` repository, whose 247,000 files are nearly all in an ignored `target/`, and peak RSS there from 261.6 MB to 9.6 MB. Still out of the 1.5× budget, for the causes below that remain open: the content hash (#3522), the lexer's aggregates (#3505–#3507; #3504 is fixed after 0.197.0) and the language registry (#3524, #3525). lnds/kaikai#3504 is measured again on the release that ships it.

## `loc`, complete: 64 languages, km's walk and filters, on kaikai 0.196.3 (superseded)

Output is byte for byte km's on every case of `tests/diff/loc.args` (`make diff-km`), JSON aside: km2's is compact, km's indented (lnds/kaikai#3521); parsed, they are equal on all eight repositories tried.

| Input | km time | km2 time | ratio | km RSS | km2 RSS |
|---|---|---|---|---|---|
| `kimun/src` | 83.6 ms | 209.5 ms | 2.5× | 12.1 MB | 8.9 MB |
| `kimun/src`, `--include-tests` | 104.6 ms | 230.7 ms | 2.2× | 11.1 MB | 9.8 MB |
| kaikai sources (`.kai` only) | 727.0 ms | 1,528.7 ms | 2.1× | 13.3 MB | 28.8 MB |
| `minerva` | 45.8 ms | 109.7 ms | 2.4× | 11.4 MB | 10.8 MB |
| `kaikai` repository | 699.3 ms | 2,226.2 ms | 3.2× | 12.5 MB | 61.1 MB |
| `kimun` repository | 96.1 ms | 4,394.5 ms | 46× | 12.1 MB | 261.6 MB |

Out of the 1.5× budget. Where the time goes, measured:

- **The walk cannot prune** (lnds/kaikai#3511): `dir.walk` lists every file, ignored trees included, before the ignore files are applied. The `kimun` repository holds 247,000 files on disk, nearly all in `target/`, and counts 276.
- **The content hash** (lnds/kaikai#3522): FNV-1a costs about 350 instructions per byte, because `bit_xor` is a runtime call and the product on its result is boxed.
- **The lexer**: about 105 ms on `kimun/src`, 10% more than the two-language lexer, built of tuples, records and variants (lnds/kaikai#3504–#3507).
- **The language registry**: each entry builds its `Spec` on demand, because a computed `const` is evaluated at every reference (lnds/kaikai#3524) and a `const` built by record spread does not compile in reasonable time (lnds/kaikai#3525).

## `loc`, lexical, idiomatic, Rust and kaikai only (superseded)

Counts are identical to km's on all three inputs:

| Input | Files | Blank | Comment | Code |
|---|---|---|---|---|
| `kimun/src` | 416 | 7,542 | 7,553 | 67,908 |
| kaikai stdlib | 96 | 2,580 | 5,619 | 12,715 |
| kaikai sources | 5,847 | 35,972 | 53,394 | 253,493 |

| Input | km time | km2 time | ratio | km RSS | km2 RSS | ratio |
|---|---|---|---|---|---|---|
| `kimun/src` | 106.1 ms | 124.6 ms | 1.17× | 11.1 MB | 4.5 MB | 0.41× |
| kaikai stdlib | 32.3 ms | 30.9 ms | 0.96× | 10.8 MB | 4.4 MB | 0.41× |
| kaikai sources | 716.1 ms | 696.9 ms | 0.97× | 13.2 MB | 13.6 MB | 1.03× |

The lexer is written the way kaikai is meant to be written: the state is a variant, a literal a `Delim` record, a step a `Step` record, and the source is split with `string.lines`. Within the 1.5× budget everywhere.

## `loc`, lexical, scalar scan (experiment, reverted)

A rewrite that avoided every aggregate in the hot loop, to measure what kaikai's aggregates cost. It was reverted because it works around kaikai instead of measuring it: km2 is written idiomatically, and a kaikai performance gap is reported upstream and measured again on the release that fixes it. The gaps are lnds/kaikai#3504 (field reads by name in patterns), #3505 (non-escaping aggregates allocated), #3506 (boxed `Int` fields), #3507 (`Option` on the native backend) and #3508 (`string.lines`).

| Input | km time | km2 time | ratio | km RSS | km2 RSS | ratio |
|---|---|---|---|---|---|---|
| `kimun/src` | 107.5 ms | 67.6 ms | 0.63× | 11.2 MB | 3.9 MB | 0.35× |
| kaikai stdlib | 30.6 ms | 18.4 ms | 0.60× | 10.7 MB | 3.8 MB | 0.36× |
| kaikai sources | 695.3 ms | 469.7 ms | 0.68× | 13.2 MB | 10.8 MB | 0.82× |

Instructions retired (`/usr/bin/time -l`, one run), which move less than wall time between sessions:

| Input | km | km2, idiomatic | km2, scalar scan |
|---|---|---|---|
| `kimun/src` | 1.16 G | 1.60 G | 0.76 G |
| kaikai sources | 8.17 G | 8.92 G | 4.77 G |

The scan reads the source in place by offset instead of splitting it into lines, and its state functions tail-call each other with scalar parameters only: the state is an `Int` code, a literal is an `Int` (`PLAIN`, `TRIPLE`, `RAW + hashes`), and a line's kind is the highest rank seen (blank < comment < code). No tuple, record, `Option` or variant is built per byte or per line. Grouping what is fixed per file (spec, text, length) into one record, read by field in the loop, cost 12% on `kimun/src` (0.68 G with every value a parameter).

Most of the memory difference is fixed cost: km's binary is 15.5 MB and links Security, CoreFoundation, SystemConfiguration, libz and iconv for its other commands; km2's is 0.76 MB and links libSystem only. What grows with the input grows faster in km2 (the walk holds every path), so the gap narrows on large inputs and will narrow further as km2 gains commands.

### What an aggregate costs in kaikai 0.196.3

Measured with 10-million-iteration tail-recursive loops, native backend, instructions per iteration:

| Loop body | instructions |
|---|---|
| `Int` arithmetic only | 13 |
| return `Option[Int]` and `??` it | 191 to 247 |
| return a variant and match it | 274 |
| return a two-field record and read both fields | 933 |
| return a pair and destructure it | 1,055 |
| destructure a pair literal in place, `let (a, b) = (x, y)` | 1,054 |

Every aggregate is heap-allocated and reference-counted, even when it never escapes the expression (#3505). Pair destructuring reads each field through `kaix_field(rec, name)`, a lookup by name with `strcmp` (#3504). An `Int` read back from an aggregate is boxed, and arithmetic on it goes through the generic `kaix_add` (#3506). Mutual tail calls are eliminated on both backends: a 100-million-step ping-pong runs in constant memory.

## How the idiomatic lexer got within budget

A version that built a step record per byte ran 6× km; skipping plain bytes without allocating brought it to 1.13×.

## `loc` over tree-sitter (discarded)

The first spike classified lines from the syntax tree. Counts matched km after the same fixes, but time did not: 1,104 ms on `kimun/src` (5×). The tree-sitter parse alone took ~470 ms single-threaded and the flattening ~200 ms, with ~430 ms more of FFI calls per node on the kaikai side. Line classification does not need a tree; tree-sitter stays for the metrics that need structure. The shim, its query support and its tests remain for those.
