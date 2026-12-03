defmodule SentinelTest do
  use ExUnit.Case

  test "review/2 returns an error for a nonexistent path (no Ollama needed)" do
    assert {:error, :enoent} = Sentinel.review("test/fixtures/does_not_exist.ex")
  end

  @tag :integration
  test "review/2 runs the elixir-code-quality agent against a real Ollama and returns a report" do
    assert {:ok, [report]} = Sentinel.review("test/fixtures/sample.ex")
    assert report.file == "test/fixtures/sample.ex"
    assert Enum.all?(report.findings, &(&1.agent == :elixir_code_quality))
  end
end
