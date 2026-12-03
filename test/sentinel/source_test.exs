defmodule Sentinel.SourceTest do
  use ExUnit.Case

  alias Sentinel.Source

  test "resolve/1 reads a single file" do
    assert {:ok, [{"test/fixtures/sample.ex", content}]} =
             Source.resolve("test/fixtures/sample.ex")

    assert content =~ "defmodule Sample"
  end

  test "resolve/1 walks a directory for .ex/.exs files" do
    assert {:ok, sources} = Source.resolve("test/fixtures")
    assert Enum.any?(sources, fn {file, _content} -> file == "test/fixtures/sample.ex" end)
  end

  test "resolve/1 returns an error for a nonexistent path" do
    assert {:error, :enoent} = Source.resolve("test/fixtures/does_not_exist.ex")
  end
end
