defmodule Examples.Smells.Traditional do
  @moduledoc """
  Annotated SMELLY/CLEAN pairs for traditional code smells discussed by
  Elixir developers.
  """

  # --- Smell: Long Parameter List ---------------------------------------------
  defmodule Smelly.LongParameterList do
    def create_user(first_name, last_name, email, phone, street, city, state, zip), do: :ok
  end

  defmodule Clean.LongParameterList do
    def create_user(%{
          first_name: _,
          last_name: _,
          email: _,
          phone: _,
          address: %{street: _, city: _, state: _, zip: _}
        }),
        do: :ok
  end

  # --- Smell: Primitive Obsession ---------------------------------------------
  defmodule Smelly.PrimitiveObsession do
    def total(amount_in_cents, currency_code), do: {amount_in_cents, currency_code}
  end

  defmodule Clean.PrimitiveObsession do
    defmodule Money do
      defstruct [:amount_in_cents, :currency_code]
    end

    def total(%Money{} = money), do: money
  end

  # --- Smell: Switch Statements (conditional on type field) --------------------
  defmodule Smelly.SwitchStatements do
    def speak(%{type: :dog}), do: "Woof"
    def speak(%{type: :cat}), do: "Meow"
    def speak(%{type: :bird}), do: "Tweet"
    # every new animal type requires touching this function (and every
    # other function that also branches on `type`)
  end

  defmodule Clean.SwitchStatements do
    defprotocol Speaks do
      def sound(animal)
    end

    defmodule Dog, do: defstruct([])
    defmodule Cat, do: defstruct([])

    defimpl Speaks, for: Dog do
      def sound(_), do: "Woof"
    end

    defimpl Speaks, for: Cat do
      def sound(_), do: "Meow"
    end
  end

  # --- Smell: Feature Envy ------------------------------------------------------
  defmodule Smelly.FeatureEnvy do
    defmodule Invoice do
      defstruct [:subtotal, :tax_rate]
    end

    # lives outside Invoice but only ever touches Invoice's fields
    def total(invoice), do: invoice.subtotal + invoice.subtotal * invoice.tax_rate
  end

  defmodule Clean.FeatureEnvy do
    defmodule Invoice do
      defstruct [:subtotal, :tax_rate]

      def total(%__MODULE__{subtotal: subtotal, tax_rate: tax_rate}) do
        subtotal + subtotal * tax_rate
      end
    end
  end
end
