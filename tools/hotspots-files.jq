# Compares `hotspots --complexity $metric` in km and km2 file by file. The
# commits and the language of a file are the same in both; so is its
# complexity, unless `cycom` or `cogcom` itself measures it otherwise. Run
# by tools/hotspots-files.sh.
#
# Inputs, slurped: $a and $b, the `hotspots --format json` of km and km2;
# $ca and $cb, that of the command that measures the complexity.

def by_path: map({key: .path, value: .}) | from_entries;
def parsed: .language | IN("Rust", "Elixir", "Elixir Script", "Kaikai");

($a[0] | by_path) as $x | ($b[0] | by_path) as $y
| ($ca[0] | by_path) as $xc | ($cb[0] | by_path) as $yc
| ($metric == "indent") as $lexical
| [$x | keys[] | select($y[.])] as $both
| [$both[] | select($x[.] != $y[.])] as $differ
| [$differ[] | select($lexical
    or ($x[.] | del(.complexity, .score)) != ($y[.] | del(.complexity, .score))
    or $x[.].complexity != $xc[.].total_complexity
    or $y[.].complexity != $yc[.].total_complexity)] as $unexplained
| [$x[] | select($y[.path] | not)] as $only_km
| "\($metric)  files \($both | length)  differ \($differ | length)  unparsed, km alone \([$only_km[] | select($lexical or parsed | not)] | length)  same order \(($a[0] | map(.path)) == ($b[0] | map(.path)))",
  ($unexplained[] | "UNEXPLAINED  \(.)  km \($x[.] | tojson)  km2 \($y[.] | tojson)"),
  ($only_km[] | select($lexical or parsed) | "ONLY km  \(.path)"),
  ($y | keys[] | select($x[.] | not) | "ONLY km2  \(.)")
