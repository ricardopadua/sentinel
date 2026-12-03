defmodule Sentinel.Agents.Supervisor do
  @moduledoc """
  Supervises the `Sentinel.Agents.CodeQuality` agent process: a crash
  while decoding a malformed LLM response gets it restarted cleanly
  instead of taking down the rest of the app.
  """

  use Supervisor

  def start_link(opts \\ []), do: Supervisor.start_link(__MODULE__, opts, name: __MODULE__)

  @impl true
  def init(_opts) do
    Supervisor.init([Sentinel.Agents.CodeQuality], strategy: :one_for_one)
  end
end
