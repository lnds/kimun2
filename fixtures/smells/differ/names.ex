defmodule Names do
  # The name as written: km drops the `?` and the `!`.
  def valid?(a, b, c, d, e), do: a and b and c and d and e

  def fetch!(a, b, c, d, e), do: {a, b, c, d, e}
end
