defmodule Examples.Refactorings.Functional do
  @moduledoc """
  Annotated BEFORE/AFTER pairs for the most-cited functional refactorings.
  """

  # --- Refactoring: Introduce pattern matching over a parameter -------------
  defmodule Before.PatternMatchingParam do
    def factorial(n) do
      case n do
        0 -> 1
        _ -> n * factorial(n - 1)
      end
    end
  end

  defmodule After.PatternMatchingParam do
    def factorial(0), do: 1
    def factorial(n), do: n * factorial(n - 1)
  end

  # --- Refactoring: Generalise a function definition -------------------------
  defmodule Before.GeneraliseFunction do
    def doubled(list), do: Enum.map(list, &(&1 * 2))
    def squared(list), do: Enum.map(list, &(&1 * &1))
  end

  defmodule After.GeneraliseFunction do
    def transform(list, fun), do: Enum.map(list, fun)
    def doubled(list), do: transform(list, &(&1 * 2))
    def squared(list), do: transform(list, &(&1 * &1))
  end

  # --- Refactoring: Turning anonymous into local functions (lambda lifting) --
  defmodule Before.LambdaLifting do
    def foo(list), do: Enum.map(list, fn x -> x * 2 end)
    def bar(list), do: Enum.map_every(list, 3, fn x -> x * 2 end)
  end

  defmodule After.LambdaLifting do
    def double(x), do: x * 2
    def foo(list), do: Enum.map(list, &double/1)
    def bar(list), do: Enum.map_every(list, 3, &double/1)
  end

  # --- Refactoring: Nested list functions to comprehension (deforestation) ---
  defmodule Before.Deforestation do
    def even_doubles(list) do
      list
      |> Enum.map(&(&1 * 2))
      |> Enum.filter(&(rem(&1, 2) == 0))
    end
  end

  defmodule After.Deforestation do
    def even_doubles(list) do
      for x <- list, doubled = x * 2, rem(doubled, 2) == 0, do: doubled
    end
  end

  # --- Refactoring: Transform a body-recursive function to a tail-recursive --
  defmodule Before.TailRecursive do
    def sum([]), do: 0
    def sum([h | t]), do: h + sum(t)
  end

  defmodule After.TailRecursive do
    def sum(list), do: sum(list, 0)
    defp sum([], acc), do: acc
    defp sum([h | t], acc), do: sum(t, acc + h)
  end

  # --- Refactoring: Equality guard to pattern matching ------------------------
  defmodule Before.EqualityGuardToMatch do
    def handle(msg) when msg.status == :ok, do: "all good"
  end

  defmodule After.EqualityGuardToMatch do
    def handle(%{status: :ok}), do: "all good"
  end

  # --- Refactoring: Improving list appending performance -----------------------
  defmodule Before.ListAppendPerf do
    def build(items) do
      Enum.reduce(items, [], fn item, acc -> acc ++ [item * 2] end)
    end
  end

  defmodule After.ListAppendPerf do
    def build(items) do
      items
      |> Enum.reduce([], fn item, acc -> [item * 2 | acc] end)
      |> Enum.reverse()
    end
  end

  # --- Refactoring: Replace function call with raw value in a pipeline start ---
  defmodule Before.RawValuePipelineStart do
    def run(id) do
      fetch_base(id)
      |> Enum.map(&(&1 * 10))
    end

    defp fetch_base(_id), do: [1, 2, 3]
  end

  defmodule After.RawValuePipelineStart do
    def run(_id) do
      [1, 2, 3]
      |> Enum.map(&(&1 * 10))
    end
  end
end
