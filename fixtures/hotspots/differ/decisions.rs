// The `for` of an `impl` header below its first line is no loop: the
// cyclomatic complexity is not km's, and neither is the score.

pub struct Wrap<T>(T);

impl<T> From<T>
    for Wrap<T>
{
    fn from(x: T) -> Self {
        Wrap(x)
    }
}
