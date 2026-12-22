// `&&` in a type is no decision, which the cyclomatic complexity of the
// legacy model reads.

pub fn same(a: &&str, b: &&str, c: &&str, d: &&str, e: &&str, f: &&str) -> bool {
    a == b
}
