// km computes the index over the lines of the inline tests too, though
// the volume and the complexity it reads leave them out; the lines by
// language count them in both.

pub fn half(x: u32) -> u32 {
    x / 2
}

#[cfg(test)]
mod tests {
    use super::half;

    // Halves an even number.
    #[test]
    fn halves() {
        if half(4) != 2 {
            panic!();
        }
    }
}
