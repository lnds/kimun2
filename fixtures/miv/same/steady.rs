// One comment line over many of code: the moderate band.

pub fn north(a: u32, b: u32, c: u32) -> u32 {
    let mut total = a + 1;
    if a > b {
        total += b * 2;
    } else if b > c {
        total += c * 3;
    }
    for step in 0..c {
        total += step;
    }
    total
}

pub fn south(a: u32, b: u32, c: u32) -> u32 {
    let mut total = a + 2;
    if a > b {
        total += b * 3;
    } else if b > c {
        total += c * 4;
    }
    for step in 0..c {
        total += step;
    }
    total
}

pub fn east(a: u32, b: u32, c: u32) -> u32 {
    let mut total = a + 3;
    if a > b {
        total += b * 4;
    } else if b > c {
        total += c * 5;
    }
    for step in 0..c {
        total += step;
    }
    total
}

pub fn west(a: u32, b: u32, c: u32) -> u32 {
    let mut total = a + 4;
    if a > b {
        total += b * 5;
    } else if b > c {
        total += c * 6;
    }
    for step in 0..c {
        total += step;
    }
    total
}

pub fn above(a: u32, b: u32, c: u32) -> u32 {
    let mut total = a + 5;
    if a > b {
        total += b * 6;
    } else if b > c {
        total += c * 7;
    }
    for step in 0..c {
        total += step;
    }
    total
}

pub fn below(a: u32, b: u32, c: u32) -> u32 {
    let mut total = a + 6;
    if a > b {
        total += b * 7;
    } else if b > c {
        total += c * 8;
    }
    for step in 0..c {
        total += step;
    }
    total
}
