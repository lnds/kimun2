// A block that `orders.rs` repeats.

pub fn invoice_total(prices: Vec<u32>, tax: u32) -> u32 {
    let mut sum = 0;
    for price in prices {
        sum += price;
    }
    if sum > tax {
        sum -= tax;
    }
    sum * 12
}
