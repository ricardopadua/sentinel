defmodule Sentinel.Report do
  @moduledoc """
  Aggregates the findings (and any failures) from all agents for a file.
  """

  alias Sentinel.Finding

  defstruct file: nil, findings: [], errors: []

  @type t :: %__MODULE__{
          file: String.t(),
          findings: [Finding.t()],
          errors: [{atom(), term()}]
        }

  @severity_order %{critical: 0, high: 1, medium: 2, low: 3}
  @severity_color %{critical: :red, high: :red, medium: :yellow, low: :cyan}

  @doc """
  Formats a report for console display (with ANSI colors).
  """
  @spec to_text(t()) :: String.t()
  def to_text(%__MODULE__{} = report) do
    header = ansi([:bright, "== #{report.file} =="])

    finding_lines =
      report.findings
      |> Enum.sort_by(&Map.get(@severity_order, &1.severity, 9))
      |> Enum.map(&finding_to_text/1)

    error_lines =
      Enum.map(report.errors, fn {agent, reason} ->
        ansi([:red, "  [#{agent}] failed: #{inspect(reason)}"])
      end)

    lines = finding_lines ++ error_lines

    lines =
      if lines == [] do
        ["  no issues found"]
      else
        lines
      end

    Enum.join([header | lines], "\n")
  end

  defp finding_to_text(%Finding{} = finding) do
    color = Map.get(@severity_color, finding.severity, :white)
    location = if finding.line, do: ":#{finding.line}", else: ""

    ansi([
      color,
      "  [#{finding.agent}] #{String.upcase(to_string(finding.severity))}#{location} — #{finding.message}",
      :reset,
      suggestion_text(finding)
    ])
  end

  defp suggestion_text(%Finding{suggestion: nil}), do: ""
  defp suggestion_text(%Finding{suggestion: suggestion}), do: "\n      suggestion: #{suggestion}"

  defp ansi(chardata), do: chardata |> IO.ANSI.format() |> IO.iodata_to_binary()
end
