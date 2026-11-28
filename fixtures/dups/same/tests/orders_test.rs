use std::collections::HashMap;

pub fn total(order: &Order, prices: &HashMap<u32, u32>) -> u32 {
    let mut sum = 0;
    for (item, qty) in &order.lines {
        let price = prices.get(item).copied().unwrap_or(0);
        sum += price * qty;
    }
    if sum > 1000 {
        sum -= sum / 10;
    }
    sum
}
