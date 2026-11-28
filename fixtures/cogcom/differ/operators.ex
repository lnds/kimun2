defmodule Shop.Bits do
  import Bitwise

  def low(n) do
    if n > 0, do: n &&& 0xFF, else: 0
  end
end
