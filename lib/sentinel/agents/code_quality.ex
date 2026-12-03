defmodule Sentinel.Agents.CodeQuality do
  @moduledoc """
  The single review agent, driven entirely by the `elixir-code-quality`
  skill at the project root (SKILL.md + `references/*.md`): 82 empirically
  cataloged Elixir refactorings and 35 code smells (Vegi & Valente, 2025 /
  2023), covering security-relevant patterns, code smells, and
  design/OTP-related refactorings in one pass.

  All of the domain knowledge lives in `Sentinel.Skill`, not here, so it
  stays a single source of truth shared with the standalone Claude Code
  skill, and works unchanged regardless of which LLM provider
  (Ollama/Claude/Codex) answers the request.
  """

  use Sentinel.Agents.Base

  alias Sentinel.Skill

  @impl Sentinel.Agents.Behaviour
  def agent_name, do: :elixir_code_quality

  @impl Sentinel.Agents.Behaviour
  def system_prompt, do: Skill.base_prompt()

  @impl Sentinel.Agents.Behaviour
  def context_for(code), do: Skill.context_for(code)
end
