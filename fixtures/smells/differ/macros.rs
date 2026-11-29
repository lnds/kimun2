// The body of a macro is a template, not a function of the file: km
// reads the `fn` written in it.
macro_rules! make {
    ($name:ident) => {
        fn $name(a: i32, b: i32, c: i32, d: i32, e: i32) -> i32 {
            a + b + c + d + e
        }
    };
}
