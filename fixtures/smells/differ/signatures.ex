defmodule Signatures do
  # A head over several lines is no body: km counts its lines.
  def spread(
        first,
        second
      ) do
    sum = first + second
    twice = sum + sum
    twice
  end
end
