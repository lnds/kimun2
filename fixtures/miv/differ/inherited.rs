// What `miv` reads differently from km it takes from `hal` and `cycom`:
// a real is one operand, and `&&` in a reference type is no decision.
// The comment lines, and so the weight of the comments, are km's.

/// Half of a value.
pub fn half(x: f64) -> f64 {
    x * 0.5
}

/// The first of some words.
pub fn first(words: &[&str]) -> Option<&&str> {
    words.first()
}
