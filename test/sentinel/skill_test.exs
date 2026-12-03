defmodule Sentinel.SkillTest do
  use ExUnit.Case

  alias Sentinel.Skill

  test "base_prompt/0 includes the skill instructions and always-on references" do
    prompt = Skill.base_prompt()

    assert prompt =~ "Elixir Code Quality"
    assert prompt =~ "Reference: refactorings-traditional.md"
    assert prompt =~ "Reference: smells-traditional.md"
    assert prompt =~ "Reference: smells-design-related.md"
    assert prompt =~ "Reference: smells-low-level.md"
    refute prompt =~ "---\nname: elixir-code-quality"
  end

  test "context_for/1 selects the functional refactorings reference for pipe/Enum-heavy code" do
    code = """
    defmodule Sample do
      def run(list), do: list |> Enum.map(&(&1 * 2)) |> Enum.sum()
    end
    """

    context = Skill.context_for(code)

    assert context =~ "Reference: refactorings-functional.md"
    refute context =~ "Reference: refactorings-elixir-specific.md"
    refute context =~ "Reference: refactorings-erlang-specific.md"
  end

  test "context_for/1 selects the elixir-specific reference for GenServer/with-heavy code" do
    code = """
    defmodule Sample do
      use GenServer

      def run(x) do
        with {:ok, y} <- fetch(x), do: y
      end
    end
    """

    context = Skill.context_for(code)

    assert context =~ "Reference: refactorings-elixir-specific.md"
  end

  test "context_for/1 returns an empty string when no marker matches" do
    assert Skill.context_for("defmodule Empty do\nend\n") == ""
  end
end
