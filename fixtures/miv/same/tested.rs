// Comments inside the test module count only when tests are included.

pub fn sign(n: i32) -> i32 {
    if n > 0 {
        1
    } else if n < 0 {
        -1
    } else {
        0
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    // Each sign once.
    // Zero included.
    #[test]
    fn signs() {
        // A panic is the failure.
        if sign(3) != 1 || sign(-3) != -1 || sign(0) != 0 {
            panic!();
        }
    }
}
