// Nested code, statements over several lines and inline tests.

pub fn shipping(weight: u32, zone: u32, express: bool) -> u32 {
    let mut cost = 0;
    if weight > 0 {
        for step in 0..zone {
            if step % 2 == 0 {
                while cost < weight {
                    if express && zone > 2 {
                        cost += step * 3;
                    }
                    cost += 1;
                }
            }
        }
    }
    cost
}

pub fn order_total(prices: Vec<u32>, tax: u32) -> u32 {
    let sum = prices
                  .iter()
                  .sum::<u32>();
    if sum > tax {
        return shipping(sum,
                        tax,
                        true);
    }
    sum * 100
}

#[cfg(test)]
mod tests {
    #[test]
    fn free() {
        if true {
            assert_eq!(super::shipping(0, 1, false), 0);
        }
    }
}
