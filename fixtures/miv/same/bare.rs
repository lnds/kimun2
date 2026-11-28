pub fn clamp(n: u32, low: u32, high: u32) -> u32 {
    if n < low {
        low
    } else if n > high {
        high
    } else {
        n
    }
}

pub fn sum(values: &[u32]) -> u32 {
    let mut total = 0;
    for v in values {
        total += v;
    }
    total
}
