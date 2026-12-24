# Compares `report` in km and km2 section by section and file by file, and
# traces each difference to the command the section is made of. Run by
# tools/report-files.sh.
#
# Inputs, slurped: $a and $b, the `report --full --format json` of km and
# km2; $ha and $hb, their `hal`; $ca and $cb, their `cycom`; $ma and $mb,
# their `mi`; $va and $vb, their `miv`.
#
# A file is `unexplained` when its section differs between km and km2 and
# the command behind the section does not, or when km2's section is not what
# km2's command says of the file. `inline tests` counts the files whose
# index moves only because km's `report` reads the lines of their inline
# tests: km's own `mi` or `miv` then agrees with km2.

def by_path: map({key: .path, value: .}) | from_entries;
def close(x; y): x == y or ((x | type) == "number" and (y | type) == "number"
  and ((x - y) | fabs) <= 1e-9 * ([(x | fabs), 1] | max));

# The files of one section: $x and $y are its entries in km and km2, $p and
# $q what the command says in each, $field and $of the value compared in
# the section and in the command.
def section($name; $x; $y; $p; $q; $field; $of):
  ($x | by_path) as $km | ($y | by_path) as $km2
  | ($p | by_path) as $says | ($q | by_path) as $says2
  | [$km2 | keys[] | select($km[.] != null)] as $both
  | [$both[] | select(close($km[.][$field]; $km2[.][$field]) | not)] as $differ
  | [$differ[] | select(close($says[.][$of]; $says2[.][$of]))] as $tests
  | [$tests[] | select($name | startswith("mi_") | not)] as $unexplained
  | [$km2 | keys[] | select(close($km2[.][$field]; $says2[.][$of]) | not)] as $astray
  | [$km | keys[] | select($km2[.] == null)] as $only_km
  | "\($name)  files \($both | length)  same \(($both | length) - ($differ | length))  by the command \(($differ | length) - ($tests | length))  inline tests \(($tests | length) - ($unexplained | length))  only in km \($only_km | length)",
    ($unexplained[] | "UNEXPLAINED  \($name)  \(.)  km \($km[.][$field])  km2 \($km2[.][$field])"),
    ($astray[] | "ASTRAY  \($name)  \(.)  report \($km2[.][$field])  command \($says2[.][$of])"),
    ($only_km[] | select(test("\\.(rs|ex|exs|kai)$")) | "ONLY km  \($name)  \(.)"),
    ($km2 | keys[] | select($km[.] == null) | "ONLY km2  \($name)  \(.)");

$a[0] as $km | $b[0] as $km2
| (("loc", "duplication", "indent") as $s
    | if $km[$s] == $km2[$s] then "\($s)  same" else "UNEXPLAINED  \($s)" end),
  section("halstead"; $km.halstead.entries; $km2.halstead.entries; $ha[0]; $hb[0]; "effort"; "effort"),
  section("cyclomatic"; $km.cyclomatic.entries; $km2.cyclomatic.entries; $ca[0]; $cb[0]; "total"; "total_complexity"),
  section("mi_visual_studio"; $km.mi_visual_studio.entries; $km2.mi_visual_studio.entries; $ma[0]; $mb[0]; "mi_score"; "mi_score"),
  section("mi_verifysoft"; $km.mi_verifysoft.entries; $km2.mi_verifysoft.entries; $va[0]; $vb[0]; "mi_score"; "mi_score")
