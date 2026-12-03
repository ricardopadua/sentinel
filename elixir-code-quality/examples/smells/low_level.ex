defmodule Examples.Smells.LowLevel do
  @moduledoc """
  Annotated SMELLY/CLEAN pairs for Elixir-specific low-level concern smells.
  """

  # --- Smell: Dynamic Atom Creation --------------------------------------------
  defmodule Smelly.DynamicAtomCreation do
    def to_role(user_supplied_string), do: String.to_atom(user_supplied_string)
  end

  defmodule Clean.DynamicAtomCreation do
    @known_roles ~w(admin editor viewer)a

    def to_role(user_supplied_string) do
      atom = String.to_existing_atom(user_supplied_string)
      if atom in @known_roles, do: {:ok, atom}, else: {:error, :unknown_role}
    rescue
      ArgumentError -> {:error, :unknown_role}
    end
  end

  # --- Smell: Accessing Non-Existent Map/Struct Fields --------------------------
  defmodule Smelly.AccessingNonExistentFields do
    def city(user), do: user.address.city
  end

  defmodule Clean.AccessingNonExistentFields do
    def city(user) do
      with {:ok, address} <- Map.fetch(user, :address),
           {:ok, city} <- Map.fetch(address, :city) do
        {:ok, city}
      else
        :error -> {:error, :missing_address}
      end
    end
  end

  # --- Smell: Complex else Clauses in "with" -------------------------------------
  defmodule Smelly.ComplexElseInWith do
    def open_decoded_file(path) do
      with {:ok, encoded} <- File.read(path),
           {:ok, value} <- Base.decode64(encoded),
           {:ok, parsed} <- Jason.decode(value),
           :ok <- validate(parsed) do
        parsed
      else
        {:error, :enoent} -> :file_missing
        {:error, :eacces} -> :file_forbidden
        :error -> :bad_encoding
        {:error, %Jason.DecodeError{}} -> :bad_json
        {:error, :invalid} -> :invalid_schema
      end
    end

    defp validate(_parsed), do: :ok
  end

  defmodule Clean.ComplexElseInWith do
    def open_decoded_file(path) do
      with {:ok, raw} <- read_file(path),
           {:ok, decoded} <- decode(raw) do
        decoded
      end
    end

    defp read_file(path) do
      case File.read(path) do
        {:ok, content} -> {:ok, content}
        {:error, _reason} -> {:error, :file_unavailable}
      end
    end

    defp decode(raw) do
      with {:ok, encoded} <- Base.decode64(raw) |> normalize(),
           {:ok, parsed} <- Jason.decode(encoded) do
        {:ok, parsed}
      end
    end

    defp normalize(:error), do: {:error, :bad_encoding}
    defp normalize({:ok, v}), do: {:ok, v}
  end

  # --- Smell: Complex Branching ---------------------------------------------------
  defmodule Smelly.ComplexBranching do
    def process(order) do
      cond do
        order.status == :cancelled -> {:error, :cancelled}
        order.status == :pending and order.paid? == false -> {:error, :unpaid}
        order.status == :pending and order.stock <= 0 -> {:error, :out_of_stock}
        order.status == :pending -> ship(order)
        order.status == :shipped -> {:error, :already_shipped}
        true -> {:error, :unknown_status}
      end
    end

    defp ship(order), do: {:ok, order}
  end

  defmodule Clean.ComplexBranching do
    def process(%{status: :cancelled}), do: {:error, :cancelled}
    def process(%{status: :shipped}), do: {:error, :already_shipped}
    def process(%{status: :pending, paid?: false}), do: {:error, :unpaid}
    def process(%{status: :pending, stock: stock}) when stock <= 0, do: {:error, :out_of_stock}
    def process(%{status: :pending} = order), do: ship(order)
    def process(_order), do: {:error, :unknown_status}

    defp ship(order), do: {:ok, order}
  end
end
