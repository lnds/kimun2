struct Wrap<T>(T);

impl<T: Clone> From<&T>
    for Wrap<T>
{
    fn from(value: &T) -> Self {
        Wrap(value.clone())
    }
}

impl<T: Default> Default for Wrap<T> {
    fn default() -> Self {
        Wrap(T::default())
    }
}
