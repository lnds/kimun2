defmodule Shop do
  # Discounts, written without atoms or keywords.

  def discounted(items, limit) do
    sum = Enum.reduce(items, 0, fn item, acc -> acc + item end)

    if sum > limit and limit > 10 do
      sum - limit
    else
      sum
    end
  end

  def rank(x) do
    case x do
      0 -> 1
      n when n > 10 -> n * 2
      _ -> x
    end
  end
end
