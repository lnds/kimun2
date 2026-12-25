#[test]
fn no_orders_ask_for_nothing() {
    assert_eq!(units(&[]), 0);
}
