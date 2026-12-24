// The totals of an order: nested code, and a block that `invoices.rs`
// repeats.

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
    let mut sum = 0;
    for price in prices {
        sum += price;
    }
    if sum > tax {
        sum -= tax;
    }
    sum * 100
}
