defmodule Examples.Smells.DesignRelated do
  @moduledoc """
  Annotated SMELLY/CLEAN pairs for Elixir-specific design-related smells.
  """

  # --- Smell: Using App Configuration for Libraries ---------------------------
  defmodule Smelly.AppConfigForLibraries do
    defmodule DashSplitter do
      def split(string) do
        parts = Application.fetch_env!(:g_config, :parts)
        String.split(string, "-", parts: parts)
      end
    end
  end

  defmodule Clean.AppConfigForLibraries do
    defmodule DashSplitter do
      def split(string, parts \\ 2) do
        String.split(string, "-", parts: parts)
      end
    end
  end

  # --- Smell: Using Exceptions for Control-Flow --------------------------------
  defmodule Smelly.ExceptionsForControlFlow do
    def fetch_user!(id) do
      case Repo.get(id) do
        nil -> raise "user not found"
        user -> user
      end
    end
  end

  defmodule Clean.ExceptionsForControlFlow do
    def fetch_user(id) do
      case Repo.get(id) do
        nil -> {:error, :not_found}
        user -> {:ok, user}
      end
    end

    def fetch_user!(id) do
      case fetch_user(id) do
        {:ok, user} -> user
        {:error, reason} -> raise "user not found: #{reason}"
      end
    end
  end

  # --- Smell: Code Organization by Process --------------------------------------
  defmodule Smelly.CodeOrganizationByProcess do
    defmodule Calculator do
      use GenServer

      def add(a, b, pid), do: GenServer.call(pid, {:add, a, b})
      def init(state), do: {:ok, state}
      def handle_call({:add, a, b}, _from, state), do: {:reply, a + b, state}
    end
  end

  defmodule Clean.CodeOrganizationByProcess do
    defmodule Calculator do
      def add(a, b), do: a + b
    end
  end

  # --- Smell: "Use" Instead of "Import" ------------------------------------------
  defmodule Smelly.UseInsteadOfImport do
    defmodule Report do
      use Enum
      def sum(list), do: Enum.sum(list)
    end
  end

  defmodule Clean.UseInsteadOfImport do
    defmodule Report do
      import Enum, only: [sum: 1]
      def total(list), do: sum(list)
    end
  end

  # --- Smell: Complex Extractions in Clauses --------------------------------------
  defmodule Smelly.ComplexExtractionsInClauses do
    def drive(%{name: n, age: a}, licensed?) when a >= 18 and licensed?, do: "#{n} can drive"
    def drive(%{name: n, age: a}, licensed?) when a < 18 or not licensed?, do: "#{n} cannot drive"
  end

  defmodule Clean.ComplexExtractionsInClauses do
    def drive(%{age: a} = user, licensed?) when a >= 18 and licensed? do
      %{name: n} = user
      "#{n} can drive"
    end

    def drive(%{age: a} = user, licensed?) when a < 18 or not licensed? do
      %{name: n} = user
      "#{n} cannot drive"
    end
  end
end
