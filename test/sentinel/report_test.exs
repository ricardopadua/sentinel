defmodule Sentinel.ReportTest do
  use ExUnit.Case

  alias Sentinel.Finding
  alias Sentinel.Report

  test "to_text/1 reports when there are no issues" do
    report = %Report{file: "lib/foo.ex", findings: [], errors: []}

    assert Report.to_text(report) =~ "no issues found"
  end

  test "to_text/1 includes findings sorted by severity and the suggestion" do
    findings = [
      %Finding{agent: :code_smell, severity: :low, message: "bad name", file: "lib/foo.ex"},
      %Finding{
        agent: :security,
        severity: :critical,
        message: "atom exhaustion",
        line: 10,
        suggestion: "use String.to_existing_atom/1",
        file: "lib/foo.ex"
      }
    ]

    report = %Report{file: "lib/foo.ex", findings: findings, errors: []}
    text = Report.to_text(report)

    critical_index = :binary.match(text, "atom exhaustion") |> elem(0)
    low_index = :binary.match(text, "bad name") |> elem(0)

    assert critical_index < low_index
    assert text =~ "suggestion: use String.to_existing_atom/1"
  end

  test "to_text/1 includes agent failures" do
    report = %Report{file: "lib/foo.ex", findings: [], errors: [{:security, :timeout}]}

    assert Report.to_text(report) =~ "[security] failed: :timeout"
  end
end
