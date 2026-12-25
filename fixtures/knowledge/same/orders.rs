/// An order and the units it asks for.
pub struct Order {
    pub units: u32,
}

pub fn units(orders: &[Order]) -> u32 {
    orders.iter().map(|o| o.units).sum()
}
