// Orders: the block in `total` is copied in invoices.rs and lib/refunds.rs.
use std::collections::HashMap;

pub struct Order {
    pub id: u32,
    pub lines: Vec<(u32, u32)>,
}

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

pub fn describe(order: &Order) -> String {
    let count = order.lines.len();

    // Blank lines and comments inside the block do not break it.
    let first = order.lines.first().map(|l| l.0).unwrap_or(0);
    let last = order.lines.last().map(|l| l.0).unwrap_or(0);
    format!("order {} with {} lines ({}..{})", order.id, count, first, last)
}

pub fn padding() {
    println!("-");
    println!("-");
    println!("-");
    println!("-");
    println!("-");
    println!("-");
    println!("-");
    println!("-");
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn totals() {
        let prices = HashMap::new();
        let order = Order { id: 1, lines: vec![] };
        assert_eq!(total(&order, &prices), 0);
        assert_eq!(total(&order, &prices), 0);
        assert_eq!(total(&order, &prices), 0);
    }
}
