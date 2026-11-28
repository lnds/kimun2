fn listed(rest: &str) -> bool {
    rest.len() > 1 && rest.starts_with(['-', '*']) && rest.ends_with(' ')
}

fn all_set(flag: bool, v: &[bool]) -> bool {
    flag && v.iter().all(|x| *x && flag)
}
