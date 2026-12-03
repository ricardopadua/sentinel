defmodule Sentinel.Skill do
  @moduledoc """
  Loads the `elixir-code-quality` skill (SKILL.md + `references/*.md`) from
  disk and turns it into LLM prompt content.

  The skill's knowledge — 82 empirically-cataloged Elixir refactorings and
  35 code smells (Vegi & Valente, 2025 / 2023) — lives entirely in that
  folder, not in Elixir source. That keeps it usable as an actual Claude
  Code skill on its own, and means the same content drives
  `Sentinel.Agents.CodeQuality` unchanged no matter which LLM
  provider (Ollama, Claude, Codex) is analyzing the code.
  """

  @default_dir Path.expand("../../elixir-code-quality", __DIR__)

  @always_on_references [
    "refactorings-traditional.md",
    "smells-traditional.md",
    "smells-design-related.md",
    "smells-low-level.md"
  ]

  @conditional_references [
    {"refactorings-functional.md", ["case ", "cond ", "|>", "Enum.", "Stream.", "for "]},
    {"refactorings-elixir-specific.md",
     ["with ", "Agent.", "Task.", "GenServer.", "Ecto.", "alias "]},
    {"refactorings-erlang-specific.md",
     ["@spec", "@type", "apply(", "spawn(", "spawn ", "send(", "receive do", "Supervisor."]}
  ]

  @doc """
  The always-on part of the system prompt: the skill's own instructions
  (SKILL.md, without its YAML frontmatter) plus the reference tables that
  apply to virtually any Elixir file, and a note tying the catalog names
  back to Sentinel's JSON finding format.
  """
  @spec base_prompt() :: String.t()
  def base_prompt do
    sections =
      [skill_instructions()] ++
        Enum.map(@always_on_references, &reference_section/1) ++
        [json_contract_note()]

    Enum.join(sections, "\n\n")
  end

  @doc """
  Extra reference tables selected based on what the code actually looks
  like (mirrors the "Load the right reference tables" step in SKILL.md),
  so a small/generic file doesn't pay for catalogs it can't match.
  """
  @spec context_for(String.t()) :: String.t()
  def context_for(code) do
    @conditional_references
    |> Enum.filter(fn {_file, markers} -> Enum.any?(markers, &String.contains?(code, &1)) end)
    |> Enum.map(fn {file, _markers} -> reference_section(file) end)
    |> Enum.join("\n\n")
  end

  defp reference_section(file) do
    "## Reference: #{file}\n\n" <> read_reference(file)
  end

  defp json_contract_note do
    ~s"""
    ## Reporting findings

    Put the exact catalog name (e.g. "Extract function", "Shotgun Surgery", "Pipeline using with") in the "category" field of each JSON finding. Use the prioritization heuristic above to pick a severity: high relevance + high prevalence items are "high"/"critical", Elixir/Erlang-specific items are "medium"/"high", everything else defaults to "medium" or "low".
    """
  end

  defp skill_instructions do
    skill_dir()
    |> Path.join("SKILL.md")
    |> File.read!()
    |> strip_frontmatter()
  end

  defp read_reference(file) do
    skill_dir()
    |> Path.join("references")
    |> Path.join(file)
    |> File.read!()
  end

  defp strip_frontmatter("---\n" <> rest) do
    case String.split(rest, "\n---\n", parts: 2) do
      [_frontmatter, body] -> String.trim_leading(body)
      _ -> rest
    end
  end

  defp strip_frontmatter(content), do: content

  defp skill_dir, do: Application.get_env(:sentinel, :skill_path, @default_dir)
end
