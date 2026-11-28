defmodule Shop.Heads do
  def reach(%{domain: domain, name: name})
      when domain in [:repo, :docs] and is_binary(name),
      do: name

  def valid?(x), do: x > 0 and x < 10
end
