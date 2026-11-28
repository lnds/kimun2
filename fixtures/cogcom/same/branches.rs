const LIMIT: usize = if cfg!(debug_assertions) { 10 } else { 100 };

fn classify(n: i32) -> &'static str {
    if n < 0 {
        "negative"
    } else if n == 0 {
        "zero"
    } else if n > 100 {
        if n > 1000 { "huge" } else { "large" }
    } else {
        "small"
    }
}

fn walk(grid: &[Vec<i32>]) -> i32 {
    let mut total = 0;
    'rows: for row in grid {
        for cell in row {
            while total > 10 {
                total -= 1;
            }
            loop {
                if *cell < 0 {
                    break 'rows;
                }
                break;
            }
        }
    }
    total
}

fn pick(x: Option<i32>, flag: bool, other: bool) -> i32 {
    match x {
        Some(v) => {
            if flag && other || !flag {
                v
            } else {
                -v
            }
        }
        None => 0,
    }
}

fn fallback(v: Option<i32>) -> i32 {
    let Some(n) = v else {
        if LIMIT > 0 { return 1 } else { return 2 }
    };
    n
}

fn chained(a: Option<i32>, b: bool) -> bool {
    if let Some(v) = a && b && v > 0 { true } else { false }
}

fn closures(v: &[i32]) -> usize {
    v.iter()
        .filter(|x| {
            if **x > 0 { true } else { false }
        })
        .count()
}

fn outer(n: i32) -> i32 {
    fn inner(m: i32) -> i32 {
        if m > 0 { m } else { -m }
    }
    inner(n)
}

fn checks(a: bool, b: bool, c: bool) {
    assert!(a && b || c);
    let both = a && b && c;
    let mixed = a || b && c;
    debug_assert!(both || mixed);
}

fn flat(n: i32) -> i32 {
    n + 1
}

fn lacking(md: &Meta) -> Vec<&'static str> {
    let mut missing = vec![];
    macro_rules! lacking {
        ($( $($field: ident),* );*) => {{
            $(
                if $(md.$field.is_none())&&* {
                    if md.strict { missing.push(stringify!($($field),*)); } else { missing.push("-"); }
                }
            )*
        }};
    }
    lacking!(license, license_file; homepage);
    missing
}

fn asserted(a: bool, b: bool, c: bool) {
    assert_eq!(a && b, b && c);
    assert!(a && (b && c));
    assert!(a && (b || c), "{}", a || b);
}
