// Read only with `--include-tests`.
#[test]
fn ships_nothing() {
    if shipping(0, 3, true) != 0 {
        panic!();
    }
}
