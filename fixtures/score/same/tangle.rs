// Nested conditions, enough of them to lower the score of the file.

pub fn tangle(a: i32, b: i32, c: i32) -> i32 {
    let mut total = 0;
    if a > 0 {
        for i in 0..a {
            if i % 2 == 0 {
                while total < b {
                    if c > 3 && b > 2 {
                        if total > c {
                            if i > 5 {
                                total += a * b - c;
                            } else {
                                total += b * c - a;
                            }
                        } else {
                            total += c * a - b;
                        }
                    }
                    total += 1;
                }
            } else {
                if i > c {
                    total -= a / 2 + b / 3 + c / 4;
                } else {
                    total -= c / 2 + a / 3 + b / 4;
                }
            }
        }
    }
    total
}
