defmodule Sentinel.LLM.Support do
  @moduledoc """
  Small helpers shared by the LLM provider clients.
  """

  @doc """
  The default request timeout (ms), read from `config :sentinel, :llm,
  :timeout`, used when a provider call doesn't override `:timeout` in opts.
  """
  @spec default_timeout() :: pos_integer()
  def default_timeout do
    :sentinel
    |> Application.get_env(:llm, [])
    |> Keyword.get(:timeout, 120_000)
  end

  @doc """
  Validates that an API key was configured, returning it wrapped in `:ok`
  or `{:error, :missing_api_key}`.
  """
  @spec fetch_api_key(String.t() | nil) :: {:ok, String.t()} | {:error, :missing_api_key}
  def fetch_api_key(nil), do: {:error, :missing_api_key}
  def fetch_api_key(""), do: {:error, :missing_api_key}
  def fetch_api_key(key) when is_binary(key), do: {:ok, key}
end
