//! A counter, with more comment than code.
//!
//! Every kind of comment the language has is here: line comments,
//! documentation and a block.

/// The larger of two counts.
///
/// Ties go to the first.
pub fn larger(a: u32, b: u32) -> u32 {
    // The comparison is the only decision.
    if a >= b {
        a
    } else {
        b
    }
}

/*
 * A block comment counts line by line,
 * blank lines apart.
 */

/// Counts up to a limit.
pub fn count(limit: u32) -> u32 {
    let mut n = 0; // a comment after code leaves the line code
    while n < limit {
        n += 1;
    }
    n
}
