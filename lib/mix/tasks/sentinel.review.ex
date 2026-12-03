defmodule Mix.Tasks.Sentinel.Review do
  @moduledoc """
  Runs the elixir-code-quality review (refactorings & code smells, per the
  `elixir-code-quality` skill) over one or more files/directories.

      mix sentinel.review lib/
      mix sentinel.review lib/my_module.ex --provider claude --model claude-sonnet-4-5
      mix sentinel.review lib/my_module.ex --provider ollama --model codellama:7b --timeout 300000

  """
  @shortdoc "Runs the Sentinel elixir-code-quality review over a path"

  use Mix.Task

  @impl Mix.Task
  def run(args) do
    Mix.Task.run("app.start")

    {opts, paths, _invalid} =
      OptionParser.parse(args, strict: [provider: :string, model: :string, timeout: :integer])

    case paths do
      [] ->
        Mix.raise(
          "usage: mix sentinel.review <path> [--provider NAME] [--model NAME] [--timeout MS]"
        )

      paths ->
        Enum.each(paths, &review_path(&1, opts))
    end
  end

  defp review_path(path, opts) do
    case Sentinel.review(path, opts) do
      {:ok, reports} ->
        Enum.each(reports, fn report ->
          report
          |> Sentinel.Report.to_text()
          |> Mix.shell().info()
        end)

      {:error, reason} ->
        Mix.shell().error("failed to analyze #{path}: #{inspect(reason)}")
    end
  end
end
