defmodule Chars do
  # A character is no number, and `?#` opens no comment: km reads the
  # digit of `?7` as a number and hides what follows `?#`.
  def digit?(c), do: c in ?3..?7

  def octal(c), do: c - ?5

  def hash(c), do: c - ?# + 77
end
