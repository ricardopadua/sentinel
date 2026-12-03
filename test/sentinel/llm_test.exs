defmodule Sentinel.LLMTest do
  use ExUnit.Case

  alias Sentinel.LLM

  test "provider_for/1 defaults to the configured provider (ollama)" do
    assert {:ok, Sentinel.LLM.Ollama} = LLM.provider_for([])
  end

  test "provider_for/1 picks the provider given as an atom" do
    assert {:ok, Sentinel.LLM.Claude} = LLM.provider_for(provider: :claude)
    assert {:ok, Sentinel.LLM.Codex} = LLM.provider_for(provider: :codex)
    assert {:ok, Sentinel.LLM.Ollama} = LLM.provider_for(provider: :ollama)
  end

  test "provider_for/1 picks the provider given as a string (e.g. from the CLI)" do
    assert {:ok, Sentinel.LLM.Claude} = LLM.provider_for(provider: "claude")
    assert {:ok, Sentinel.LLM.Codex} = LLM.provider_for(provider: "codex")
  end

  test "provider_for/1 returns an error for an unknown provider" do
    assert {:error, {:unknown_provider, "bedrock"}} = LLM.provider_for(provider: "bedrock")
    assert {:error, {:unknown_provider, :bedrock}} = LLM.provider_for(provider: :bedrock)
  end
end
