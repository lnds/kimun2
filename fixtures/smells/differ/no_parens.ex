defmodule NoParens do
  # A function declared without parentheses has no parameter: km counts
  # the arguments of the first call in its body.
  def change do
    create(index(:logs, [:actor], :asc, :concurrently, :named))
  end
end
