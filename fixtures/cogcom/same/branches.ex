defmodule Shop.Orders do
  if Mix.env() == :test do
    @limit 10
  end

  def status(order) do
    if order.paid do
      :paid
    else
      :pending
    end
  end

  def total(items, discount) do
    case items do
      [] ->
        0

      items ->
        sum = Enum.sum(items)

        if discount > 0 and sum > 100 or discount < 0 do
          sum - discount
        else
          sum
        end
    end
  end

  def route(kind) do
    cond do
      kind == :fast -> :air
      kind == :slow -> unless @limit, do: :sea
      true -> :road
    end
  end

  def checkout(cart) do
    with {:ok, items} <- fetch(cart),
         {:ok, paid} <- charge(items) do
      for item <- paid do
        receive do
          {:ack, ^item} -> if item, do: :ok
        end
      end
    else
      _ -> :error
    end
  end

  def safely(fun) do
    try do
      if fun, do: fun.()
    rescue
      e ->
        if e, do: :failed
    end
  end

  def guarded(x) do
    case x do
      {:ok, v} -> v
      _ -> nil
    end
  rescue
    _ -> :err
  end

  def plain(x), do: x + 1
end
