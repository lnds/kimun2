fn widths(text: &str) -> usize {
    text.chars()
        .map(|c| match c {
            'i' => 1,
            c if c.is_uppercase() => 3,
            _ => 2,
        })
        .sum()
}
