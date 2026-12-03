defmodule Sentinel.LLM.Provider do
  @moduledoc """
  Behaviour implemented by every LLM backend (Ollama, Claude, Codex, ...).
  """

  @callback chat(system_prompt :: String.t(), user_prompt :: String.t(), opts :: keyword()) ::
              {:ok, String.t()} | {:error, term()}
end
