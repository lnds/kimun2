struct Point {
    x: i32,
    y: i32,
}

fn positive(points: &[Point]) -> usize {
    let mut n = 0;
    for Point { x, y } in points {
        if *x > 0 && *y > 0 {
            n += 1;
        }
    }
    n
}
