fn guarded(x: Option<i32>) -> i32 {
    match x {
        Some(v) if v > 0 => v,
        _ => {
            if true { 1 } else { 2 }
        }
    }
}
