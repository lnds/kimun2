fn spaces(v: &[u8]) -> usize {
    v.iter().filter(|&&c| c == b' ').count()
}

fn first(names: &[&&str]) -> Option<usize> {
    names.first().map(|_| 0)
}

fn named() -> usize {
    macro_rules! count {
        ($($name:ident)||*) => { 0 $(+ { let _ = stringify!($name); 1 })* };
    }
    count!(a || b)
}
