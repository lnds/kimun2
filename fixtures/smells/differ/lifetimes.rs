// The quote of a lifetime opens no literal: km hides what follows it on
// the line, and reads a line that writes `'static` twice as a `static`
// declaration.
fn tick(label: &'static str) -> u32 { wait(label, 250) }

fn kinds() -> [(&'static [&'static str], u8); 3] {
    TABLE
}
