defmodule Smells do
  @moduledoc """
  Every smell, written where km and km2 read it alike: 42 here is text.
  """

  @limit 4096

  # TODO: split this function
  def long(input) do
    total = String.length(input)

    if total > 80 do
      total * 3
    else
      # a plain comment
      text = "not 99 here"
      total + String.length(text)
    end
  end

  def wide(a, %{b: b} = m, [h | t], {x, y}, opt \\ 5) when a > 0 do
    {a, b, m, h, t, x, y, opt}
  end

  defp short(a), do: a + 1

  def none, do: :ok

  def rescued(path) do
    File.read!(path)
  rescue
    _ -> 404
  end

  # FIXME later
  # old = compute(1, 2);
  # if old > 3 do return old; end
  def table() do
    named = %{retries: 5, depth: 12}
    offsets = [16, 32, 64]
    trivial = 0 + 1 + 2 - 1
    wait(250)
    {named, offsets, trivial, scale(-8)}
  end

  def quoted(x), do: [:"k #{x + 52}", "key #{x + 71}": 72, "plain key": 73]

  defmacro generate(name) do
    quote do
      def generated(a, b, c, d, e), do: {unquote(name), a + b + c + d + e}
    end
  end
end
