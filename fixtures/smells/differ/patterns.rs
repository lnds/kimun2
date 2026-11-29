// The braces of a pattern in the parameter list are no body: km ends the
// function where they close.
fn area(
    &Size {
        width,
        height,
    }: &Size,
) -> u32 {
    let doubled = width + width;
    let halved = doubled / 2;
    let scaled = halved * height;
    let total = scaled + scaled;
    total - scaled
}
