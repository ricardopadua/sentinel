defmodule Sample do
  def run(input) do
    name = String.to_atom(input)
    Process.sleep(1000)
    name
  end
end
