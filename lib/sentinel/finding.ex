defmodule Sentinel.Finding do
  @moduledoc """
  A single finding reported by an analysis agent.
  """

  @enforce_keys [:agent, :severity, :message]
  defstruct [:agent, :category, :severity, :file, :line, :message, :suggestion]

  @type severity :: :low | :medium | :high | :critical

  @type t :: %__MODULE__{
          agent: atom(),
          category: String.t() | nil,
          severity: severity(),
          file: String.t() | nil,
          line: non_neg_integer() | nil,
          message: String.t(),
          suggestion: String.t() | nil
        }

  @doc """
  Builds a list of `Finding`s from the already-decoded JSON maps returned
  by an agent.
  """
  @spec from_llm_maps([map()], atom(), String.t()) :: [t()]
  def from_llm_maps(maps, agent, file) when is_list(maps) do
    Enum.map(maps, &from_llm_map(&1, agent, file))
  end

  defp from_llm_map(map, agent, file) do
    %__MODULE__{
      agent: agent,
      category: map["category"],
      severity: parse_severity(map["severity"]),
      file: file,
      line: map["line"],
      message: map["message"] || "",
      suggestion: map["suggestion"]
    }
  end

  defp parse_severity(severity) when is_binary(severity) do
    case String.downcase(severity) do
      "critical" -> :critical
      "high" -> :high
      "medium" -> :medium
      "low" -> :low
      _ -> :medium
    end
  end

  defp parse_severity(_severity), do: :medium
end
