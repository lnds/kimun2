defmodule Sigils do
  # A sigil's text is a literal: km reads the numbers in it, takes the
  # `#` of what it interpolates for a comment, and loses the functions
  # after one that holds a quote.
  def heading(html) do
    Regex.replace(~r/<h([3-6])>#{html}/, html, "")
  end

  def padded(value), do: String.length(~s(#{value})) + 88

  def quoted(value) do
    ~s|"#{value}|
  end

  def after_quote(a, b, c, d, e) do
    a + b + c + d + e + 77
  end
end
