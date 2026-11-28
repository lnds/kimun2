fn later(ready: bool) -> Option<i32> {
    ready.then(|| {
        if ready { 1 } else { 2 }
    })
}

fn typed(v: &[i32]) -> Vec<i32> {
    v.iter()
        .map(|x| -> i32 {
            if *x > 0 { 1 } else { 0 }
        })
        .collect()
}
