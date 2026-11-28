defmodule Ledger do
  # Balances, written without atoms or keywords.
  #
  # The comments here are a third of the file.

  # The balance after a list of movements.
  def balance(movements, start) do
    Enum.reduce(movements, start, fn m, acc -> acc + m end)
  end

  # Whether a movement overdraws the account.
  # A limit of zero allows nothing below zero.
  def overdrawn(amount, balance, limit) do
    if balance - amount < 0 - limit do
      true
    else
      false
    end
  end

  # The fee of a movement, by size.
  def fee(amount) do
    cond do
      amount > 1000 -> 10
      amount > 100 -> 5
      true -> 0
    end
  end
end
