defmodule Interpolation do
  # Code a string interpolates may hold a string: km reads the number in
  # one as code and, when the inner string interpolates too, takes its
  # quote for the end of the outer string, hides the rest of the line
  # and loses the functions after it.
  def quoted(x), do: "#{inspect("2.5")} #{x}"

  def nested(x), do: String.length("a #{inspect("b #{x} c")} d") + 77

  def after_it(a, b, c, d, e), do: a + b + c + d + e
end
