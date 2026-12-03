defmodule Examples.Refactorings.Traditional do
  @moduledoc """
  Annotated BEFORE/AFTER pairs for the highest-impact traditional
  refactorings from the Elixir refactoring catalog. Each pair is tagged
  with the exact catalog refactoring name.
  """

  # --- Refactoring: Rename an identifier ---------------------------------
  defmodule Before.Rename do
    def calc(x, y), do: x * y + tax(x)
    defp tax(x), do: x * 0.1
  end

  defmodule After.Rename do
    def total_price(unit_price, quantity), do: unit_price * quantity + sales_tax(unit_price)
    defp sales_tax(unit_price), do: unit_price * 0.1
  end

  # --- Refactoring: Extract function --------------------------------------
  defmodule Before.ExtractFunction do
    def checkout(cart, user, card) do
      total = Enum.reduce(cart.items, 0, &(&2 + &1.price))
      # print receipt
      IO.puts("Order for #{user.name}")
      IO.puts("Total: $#{total}")
      IO.puts("Paid with card ending in #{String.slice(card.number, -4, 4)}")
      {:ok, total}
    end
  end

  defmodule After.ExtractFunction do
    def checkout(cart, user, card) do
      total = Enum.reduce(cart.items, 0, &(&2 + &1.price))
      print_receipt(user, total, card)
      {:ok, total}
    end

    defp print_receipt(user, total, card) do
      IO.puts("Order for #{user.name}")
      IO.puts("Total: $#{total}")
      IO.puts("Paid with card ending in #{String.slice(card.number, -4, 4)}")
    end
  end

  # --- Refactoring: Extract constant --------------------------------------
  defmodule Before.ExtractConstant do
    def retry?(attempts), do: attempts < 3
  end

  defmodule After.ExtractConstant do
    @max_retries 3
    def retry?(attempts), do: attempts < @max_retries
  end

  # --- Refactoring: Extract expressions ------------------------------------
  defmodule Before.ExtractExpressions do
    def shipping_cost(order) do
      (order.weight_kg * 2.5 + order.distance_km * 0.1) * (1 + order.fragile_surcharge / 100)
    end
  end

  defmodule After.ExtractExpressions do
    def shipping_cost(order) do
      base_cost = order.weight_kg * 2.5 + order.distance_km * 0.1
      surcharge_multiplier = 1 + order.fragile_surcharge / 100
      base_cost * surcharge_multiplier
    end
  end

  # --- Refactoring: Grouping parameters in tuple ----------------------------
  defmodule Before.GroupingParameters do
    def draw_line(x1, y1, x2, y2), do: {x1, y1, x2, y2}
  end

  defmodule After.GroupingParameters do
    def draw_line({x1, y1}, {x2, y2}), do: {x1, y1, x2, y2}
  end

  # --- Refactoring: Reducing a boolean equality expression -------------------
  defmodule Before.ReducingBooleanEquality do
    def weekend?(day), do: day == :saturday or day == :sunday
  end

  defmodule After.ReducingBooleanEquality do
    def weekend?(day), do: day in [:saturday, :sunday]
  end

  # --- Refactoring: Simplifying checks by using truthness condition ----------
  defmodule Before.TruthnessCondition do
    def display_name(user) do
      if is_nil(user.nickname), do: user.full_name, else: user.nickname
    end
  end

  defmodule After.TruthnessCondition do
    def display_name(user), do: user.nickname || user.full_name
  end
end
