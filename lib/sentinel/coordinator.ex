defmodule Sentinel.Coordinator do
  @moduledoc """
  Orchestrates the review: resolves the files for a path and analyzes each
  one through `Sentinel.Agents.CodeQuality`, running different files
  concurrently (via `Task.Supervisor`), producing a `%Sentinel.Report{}`
  per file.
  """

  use GenServer

  alias Sentinel.Agents.CodeQuality
  alias Sentinel.Report
  alias Sentinel.Source

  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @doc """
  Analyzes a file or directory, returning `{:ok, [%Sentinel.Report{}]}`
  (one report per file) or `{:error, reason}`.
  """
  @spec review(String.t(), keyword()) :: {:ok, [Report.t()]} | {:error, term()}
  def review(path, opts \\ []) do
    GenServer.call(__MODULE__, {:review, path, opts}, :infinity)
  end

  @impl true
  def init(_opts), do: {:ok, %{}}

  @impl true
  def handle_call({:review, path, opts}, _from, state) do
    result =
      with {:ok, sources} <- Source.resolve(path) do
        {:ok, review_sources(sources, opts)}
      end

    {:reply, result, state}
  end

  defp review_sources(sources, opts) do
    timeout = Keyword.get(opts, :timeout, 120_000)

    results =
      Task.Supervisor.async_stream_nolink(
        Sentinel.TaskSupervisor,
        sources,
        fn {file, code} -> review_file(file, code, opts) end,
        timeout: timeout + 5_000,
        on_timeout: :kill_task
      )

    sources
    |> Enum.zip(results)
    |> Enum.map(&to_report/1)
  end

  defp review_file(file, code, opts) do
    case CodeQuality.analyze(code, file, opts) do
      {:ok, findings} ->
        %Report{file: file, findings: findings, errors: []}

      {:error, reason} ->
        %Report{file: file, findings: [], errors: [{:elixir_code_quality, reason}]}
    end
  end

  defp to_report({_source, {:ok, report}}), do: report

  defp to_report({{file, _code}, {:exit, reason}}) do
    %Report{file: file, findings: [], errors: [{:elixir_code_quality, reason}]}
  end
end
