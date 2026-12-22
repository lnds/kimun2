// The same block again, under another name.

pub fn yearly(prices: Vec<u32>, tax: u32) -> u32 {
    let mut sum = 0;
    for price in prices {
        sum += price;
    }
    if sum > tax {
        sum -= tax;
    }
    sum
}
