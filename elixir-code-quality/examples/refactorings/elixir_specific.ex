defmodule Examples.Refactorings.ElixirSpecific do
  @moduledoc """
  Annotated BEFORE/AFTER pairs for Elixir-specific refactorings.
  """

  # --- Refactoring: Pipeline using "with" ------------------------------------
  defmodule Before.PipelineUsingWith do
    def update_game_state(state, index, user_id) do
      {move, _} = valid_move(state, index)

      if move == :ok do
        case players_turn(state, user_id) do
          {:ok, marker} -> play_turn(state, index, marker)
          other -> other
        end
      else
        {:error, :invalid_move}
      end
    end

    defp valid_move(_state, _index), do: {:ok, nil}
    defp players_turn(_state, _user_id), do: {:ok, :x}
    defp play_turn(_state, _index, marker), do: {:ok, marker}
  end

  defmodule After.PipelineUsingWith do
    def update_game_state(state, index, user_id) do
      with {:ok, _} <- valid_move(state, index),
           {:ok, marker} <- players_turn(state, user_id) do
        play_turn(state, index, marker)
      else
        other -> other
      end
    end

    defp valid_move(_state, _index), do: {:ok, nil}
    defp players_turn(_state, _user_id), do: {:ok, :x}
    defp play_turn(_state, _index, marker), do: {:ok, marker}
  end

  # --- Refactoring: Transform nested "if" statements into a "cond" -----------
  defmodule Before.NestedIfToCond do
    def classify_bmi(bmi) do
      if bmi < 18.5 do
        "Underweight"
      else
        if bmi < 25.0 do
          "Normal weight"
        else
          if bmi < 30.0 do
            "Overweight"
          else
            "Obesity"
          end
        end
      end
    end
  end

  defmodule After.NestedIfToCond do
    def classify_bmi(bmi) do
      cond do
        bmi < 18.5 -> "Underweight"
        bmi < 25.0 -> "Normal weight"
        bmi < 30.0 -> "Overweight"
        true -> "Obesity"
      end
    end
  end

  # --- Refactoring: Default value for an absent key in a map -----------------
  defmodule Before.DefaultValueAbsentKey do
    def theme(prefs) do
      if Map.has_key?(prefs, :theme), do: prefs.theme, else: "light"
    end
  end

  defmodule After.DefaultValueAbsentKey do
    def theme(prefs), do: Map.get(prefs, :theme, "light")
  end

  # --- Refactoring: Generalise a process abstraction --------------------------
  defmodule Before.GeneraliseProcessAbstraction do
    defmodule DatabaseServer do
      use Task

      def start_link, do: Task.start_link(&loop/0)

      defp loop do
        receive do
          {:run_query, caller, query} ->
            send(caller, {:query_result, run_query(query)})
        end

        loop()
      end

      def get(server_pid, query) do
        send(server_pid, {:run_query, self(), query})

        receive do
          {:query_result, result} -> result
        end
      end

      defp run_query(_query), do: :ok
    end
  end

  defmodule After.GeneraliseProcessAbstraction do
    defmodule DatabaseServer do
      use GenServer

      def start_link, do: GenServer.start_link(__MODULE__, nil)
      def get(server_pid, query), do: GenServer.call(server_pid, {:run_query, query})

      @impl true
      def handle_call({:run_query, query}, _from, state) do
        {:reply, run_query(query), state}
      end

      defp run_query(_query), do: :ok
    end
  end
end
