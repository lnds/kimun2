//! Every smell, written where km and km2 read it alike.

const LIMIT: usize = 4096;
static RETRIES: u32 = 7;

enum Code {
    Missing = 404,
    Gone = 410,
}

/// Documentation with code is an example, not dead code:
///     let x = retry(3);
///     if x { return; }
pub fn short(a: i32) -> i32 {
    a + 1
}

// TODO: split this function
pub fn long(input: &str) -> usize {
    let mut total = 0;
    for ch in input.chars() {
        if ch == 'x' {
            total += 42;
        }
        // a plain comment
        let text = "not 99 here";
        total += text.len();
    }
    total
}

fn wide(a: i32, b: (i32, i32), c: Vec<Option<u8>>, d: [u8; 2], e: &str) -> i32 {
    a + b.0 + c.len() as i32 + d[1] as i32 + e.len() as i32
}

impl Shape {
    fn method(&self, x: f64, y: f64, w: f64, h: f64) -> f64 {
        (x + w) * (y + h) * 0.5
    }

    fn none() {}
}

// fixme later
// let old = compute(1, 2);
// if old > 3 { return old; }
// HACK around the cache
/* XXX block marker */
// a bug in prose is no marker, BUG is
// the debugging todolist is no marker either
fn table() -> [u32; 3] {
    let named = Config { retries: 5, depth: 12 };
    let offsets = [16, 32, 64];
    let trivial = 0 + 1 + 2 - 1;
    let ratio = 1.5e-3;
    wait(250);
    let negative = scale(-8);
    [offsets[0], named.retries, 9000]
}

fn outer() -> i32 {
    fn inner(a: i32, b: i32, c: i32, d: i32, e: i32) -> i32 {
        a + b + c + d + e
    }
    inner(1, 2, 0, 1, 2)
}

#[cfg(test)]
mod tests {
    // TODO: left out with the tests
    fn helper(a: i32, b: i32, c: i32, d: i32, e: i32) -> i32 {
        a * 1000
    }
}
