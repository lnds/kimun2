// `hal` counts a real as one operand, so the volume and the effort are not
// km's, nor is the index computed from them; the branches are.

pub fn blend(a: f64, b: f64) -> f64 {
    let x = a * 0.25 + b * 0.75;
    x * 1.5
}
