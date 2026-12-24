// The `for` of an `impl` header below its first line is no loop, so the
// cyclomatic complexity is not km's, nor is the index computed from it;
// the operators and operands are.

pub struct Wrap<T>(T);

impl<T> From<T>
    for Wrap<T>
{
    fn from(x: T) -> Self {
        Wrap(x)
    }
}
