defmodule Sentinel.LLM do
  @moduledoc """
  Switches between LLM providers (Ollama, Claude, Codex, ...) and forwards
  a chat request to whichever one is selected.

  The provider is picked per call via `opts[:provider]` (`:ollama`,
  `:claude`, `:codex`, or the equivalent strings), falling back to
  `config :sentinel, :llm, :provider` (defaults to `"ollama"`) when the
  option is not given. Everything else in `opts` (e.g. `:model`,
  `:api_key`, `:timeout`) is forwarded as-is to the chosen provider.
  """

  @behaviour Sentinel.LLM.Provider

  @providers %{
    ollama: Sentinel.LLM.Ollama,
    claude: Sentinel.LLM.Claude,
    codex: Sentinel.LLM.Codex
  }

  @impl true
  def chat(system_prompt, user_prompt, opts \\ []) do
    with {:ok, provider} <- provider_for(opts) do
      provider.chat(system_prompt, user_prompt, opts)
    end
  end

  @doc """
  Resolves which provider module handles `opts[:provider]` (or the
  configured default), without making a network call. Useful for
  introspection and for testing the switching logic in isolation.
  """
  @spec provider_for(keyword()) :: {:ok, module()} | {:error, {:unknown_provider, term()}}
  def provider_for(opts \\ []) do
    name = Keyword.get(opts, :provider) || default_provider()

    case Map.fetch(@providers, normalize(name)) do
      {:ok, module} -> {:ok, module}
      :error -> {:error, {:unknown_provider, name}}
    end
  end

  defp default_provider do
    :sentinel
    |> Application.get_env(:llm, [])
    |> Keyword.get(:provider, "ollama")
  end

  defp normalize(name) when is_atom(name), do: name
  defp normalize("ollama"), do: :ollama
  defp normalize("claude"), do: :claude
  defp normalize("codex"), do: :codex
  defp normalize(other), do: other
end
