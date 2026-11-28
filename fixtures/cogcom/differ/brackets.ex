defmodule Shop.Batch do
  def run(items) do
    Enum.map(items, fn item ->
      case item do
        {:ok, v} -> if v, do: v
        _ -> nil
      end
    end)
  end

  def quick(items), do: Enum.filter(items, fn x -> if x, do: true end)
end
