// A signature over several lines is no body: km counts its lines.
pub fn spread(
    first: i32,
    second: i32,
) -> i32 {
    let sum = first + second;
    let twice = sum + sum;
    twice
}

fn bounded<T>(value: T) -> T
where
    T: Clone,
{
    let copy = value.clone();
    copy
}
