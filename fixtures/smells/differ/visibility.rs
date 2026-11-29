// km takes the parentheses of `pub(crate)` for the parameter list when
// the list spans lines, and counts no parameter.
pub(crate) fn restricted(
    a: i32,
    b: i32,
    c: i32,
    d: i32,
    e: i32,
) -> i32 {
    a + b + c + d + e
}
