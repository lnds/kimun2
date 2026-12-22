// `hal` counts a real as one operand, so the effort is not km's; nothing
// here nests or decides, so every other input is.

pub fn blend(a: f64, b: f64, c: f64) -> f64 {
    let x = a * 0.25 + b * 0.5 + c * 0.75 + 1.5;
    let y = a * 1.25 + b * 1.75 + c * 2.25 + 2.5;
    let z = a * 2.75 + b * 3.25 + c * 3.75 + 3.5;
    let u = x * y + y * z + z * x + 4.5;
    let v = x / y + y / z + z / x + 5.5;
    let w = u * v + v * x + u * y + 6.5;
    x * 0.125 + y * 0.375 + z * 0.625 + u * 0.875 + v * 1.125 + w * 1.375
}
