# Compares `score` in km and km2 file by file, and tells what moved each
# file whose score differs: its highest cognitive complexity or its
# Halstead effort, as `cogcom` and `hal` report them. Those are the only
# inputs of the default model where km2 measures otherwise, so a file left
# `unexplained` is a bug. Run by tools/score-files.sh.
#
# Inputs, slurped: $a and $b, the `score --format json` of km and km2 with
# every file listed; $ac and $bc, their `cogcom`; $ah and $bh, their `hal`.

def by_path(f): map({key: .path, value: f}) | from_entries;
def same(x; y): x != null and y != null and ((x - y) | fabs) < 1e-9;
def round2: . * 100 | round / 100;

$a[0] as $km | $b[0] as $km2
| ($km.needs_attention | by_path(.score)) as $x
| ($km2.needs_attention | by_path(.score)) as $y
| ($ac[0] | by_path(.max_complexity)) as $xc
| ($bc[0] | by_path(.max_complexity)) as $yc
| ($ah[0] | by_path(.effort)) as $xh
| ($bh[0] | by_path(.effort)) as $yh
| [$x | keys[] | select($y[.] != null)] as $both
| [$both[] | select(same($x[.]; $y[.]) | not)] as $differ
| [$differ[] | select($xc[.] != $yc[.])] as $cognitive
| [$differ[] | select(same($xh[.]; $yh[.]) | not)] as $effort
| [$differ[] | $y[.] - $x[.]] as $deltas
| ($differ - $cognitive - $effort) as $unexplained
| ([$x | keys[] | select($y[.] == null)]) as $only_km
| ([$y | keys[] | select($x[.] == null)]) as $only_km2
| "project  km \($km.score | round2) \($km.grade)  km2 \($km2.score | round2) \($km2.grade)  \($km2.score - $km.score | round2)",
  (range($km.dimensions | length) as $i
    | "  \($km.dimensions[$i].name)  \($km.dimensions[$i].score | round2)  \($km2.dimensions[$i].score | round2)"),
  "files  \($both | length)  same \(($both | length) - ($differ | length))  differ \($differ | length)  by cognitive \($cognitive | length)  by effort \($effort | length)  over 1 point \([$deltas[] | select(fabs > 1)] | length)  over 5 points \([$deltas[] | select(fabs > 5)] | length)  most \([$deltas[] | fabs] | max // 0 | round2)",
  (([$differ[] | {p: ., d: ($y[.] - $x[.])}] | sort_by(.d | -fabs))[0:5][]
    | .p as $p | "moved \(.d | round2)  \($p)  cognitive \($xc[$p]) \($yc[$p])  effort \($xh[$p] // 0 | round) \($yh[$p] // 0 | round)"),
  ($unexplained[] | "UNEXPLAINED  \(.)  km \($x[.])  km2 \($y[.])"),
  ($only_km[] | "ONLY km  \(.)"),
  ($only_km2[] | "ONLY km2  \(.)")
