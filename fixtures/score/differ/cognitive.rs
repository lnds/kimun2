// `cogcom` nests the block after a guard and the blocks inside
// parentheses as the tree does, so the highest complexity here is not
// km's. Operators and operands are the same in both.

pub fn pick(x: Option<i32>, y: i32) -> i32 {
    match x {
        Some(v) if v > 0 => v,
        _ => {
            if y > 1 {
                if y > 2 {
                    if y > 3 {
                        1
                    } else {
                        2
                    }
                } else {
                    3
                }
            } else {
                4
            }
        }
    }
}
