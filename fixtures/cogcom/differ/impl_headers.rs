struct Wrap<T>(T);

impl<T: PartialEq<U>, U>
    PartialEq<Wrap<U>> for Wrap<T>
{
    fn eq(&self, other: &Wrap<U>) -> bool {
        self.0 == other.0
    }
}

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
