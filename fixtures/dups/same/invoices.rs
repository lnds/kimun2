use std::collections::HashMap;

pub struct Invoice {
    pub number: u32,
    pub lines: Vec<(u32, u32)>,
}

pub fn amount(order: &Invoice, prices: &HashMap<u32, u32>) -> u32 {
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

pub fn describe(order: &Invoice) -> String {
    let count = order.lines.len();
    // A different comment here.
    let first = order.lines.first().map(|l| l.0).unwrap_or(0);

    let last = order.lines.last().map(|l| l.0).unwrap_or(0);
    format!("order {} with {} lines ({}..{})", order.id, count, first, last)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn amounts() {
        let prices = HashMap::new();
        let order = Invoice { number: 1, lines: vec![] };
        assert_eq!(amount(&order, &prices), 0);
        assert_eq!(amount(&order, &prices), 0);
        assert_eq!(amount(&order, &prices), 0);
    }
}
