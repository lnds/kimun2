defmodule Shop.Near do
  def near(a, b) do
    in_range(a, 0, 9) or in_range(b, 0, 9) or a == b
  end
end
