defmodule Sentinel do
  @moduledoc """
  Elixir code review system driven by the `elixir-code-quality` skill (see
  the project root): 82 empirically cataloged refactorings and 35 code
  smells, covering security-relevant patterns, code smells, and
  design/OTP concerns in a single pass.

  The review runs through `Sentinel.Agents.CodeQuality` (a
  supervised GenServer — see `Sentinel.Agents.Supervisor`), and
  `Sentinel.Coordinator` orchestrates the analysis across files in
  parallel. The underlying LLM (Ollama, Claude, or Codex) is selected via
  `opts[:provider]` — see `Sentinel.LLM`.
  """

  alias Sentinel.Coordinator
  alias Sentinel.Report

  @doc """
  Analyzes a file or directory and returns `{:ok, [%Sentinel.Report{}]}`.

  ## Examples

      Sentinel.review("lib/my_module.ex")
      Sentinel.review("lib/", provider: :ollama, model: "codellama:7b")
      Sentinel.review("lib/", provider: :claude, model: "claude-sonnet-4-5")

  """
  @spec review(String.t(), keyword()) :: {:ok, [Report.t()]} | {:error, term()}
  def review(path, opts \\ []), do: Coordinator.review(path, opts)
end
