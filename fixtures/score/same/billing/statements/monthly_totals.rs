// A block that `yearly_totals.rs` repeats, under a path the table shortens.

pub fn monthly(prices: Vec<u32>, tax: u32) -> u32 {
    let mut sum = 0;
    for price in prices {
        sum += price;
    }
    if sum > tax {
        sum -= tax;
    }
    sum * 12
}

#[cfg(test)]
mod tests {
    use super::monthly;

    #[test]
    fn totals() {
        if monthly(vec![1, 2], 0) != 36 {
            panic!();
        }
    }
}
