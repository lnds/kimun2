defmodule Shop.Greeting do
  def greet(name, nick) do
    "hello #{name || nick}"
  end
end
