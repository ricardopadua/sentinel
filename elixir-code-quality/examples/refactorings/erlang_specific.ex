defmodule Examples.Refactorings.ErlangSpecific do
  @moduledoc """
  Annotated BEFORE/AFTER pairs for Erlang/OTP-ecosystem refactorings.
  """

  # --- Refactoring: Typing parameters and return values -----------------------
  defmodule Before.TypingParams do
    def set_background(rgb), do: do_something(rgb)
    defp do_something(_rgb), do: :ok
  end

  defmodule After.TypingParams do
    @spec set_background({integer(), integer(), integer()}) :: atom()
    def set_background(rgb), do: do_something(rgb)
    defp do_something(_rgb), do: :ok
  end

  # --- Refactoring: From meta to normal function application ------------------
  defmodule Before.MetaToNormalApplication do
    def sorted(list), do: Kernel.apply(Enum, :sort, [list])
  end

  defmodule After.MetaToNormalApplication do
    def sorted(list), do: Enum.sort(list)
  end

  # --- Refactoring: Remove unnecessary calls to length/1 -----------------------
  defmodule Before.RemoveLengthGuard do
    def empty?(list) when length(list) == 0, do: true
    def empty?(_list), do: false
  end

  defmodule After.RemoveLengthGuard do
    def empty?([]), do: true
    def empty?(_list), do: false
  end

  # --- Refactoring: Moving error-handling mechanisms to supervision trees -----
  defmodule Before.LetItCrash do
    def process(data) do
      try do
        do_risky_thing(data)
      rescue
        _ -> {:error, :failed}
      end
    end

    defp do_risky_thing(_data), do: :ok
  end

  # After: remove the defensive try/rescue and let a supervisor restart the
  # process on crash instead (supervision tree definition lives in
  # Application/Supervisor modules, not shown here).
  defmodule After.LetItCrash do
    def process(data), do: do_risky_thing(data)
    defp do_risky_thing(_data), do: :ok
  end
end
