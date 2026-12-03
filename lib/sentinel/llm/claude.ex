defmodule Sentinel.LLM.Claude do
  @moduledoc """
  HTTP client for the Anthropic Messages API.
  """

  @behaviour Sentinel.LLM.Provider

  alias Sentinel.LLM.Support

  @default_base_url "https://api.anthropic.com"
  @default_model "claude-sonnet-4-5"
  @anthropic_version "2023-06-01"

  @impl true
  def chat(system_prompt, user_prompt, opts \\ []) do
    config = Application.get_env(:sentinel, :claude, [])
    base_url = Keyword.get(opts, :base_url) || config[:base_url] || @default_base_url
    model = Keyword.get(opts, :model) || config[:model] || @default_model
    timeout = Keyword.get(opts, :timeout) || Support.default_timeout()
    api_key = Keyword.get(opts, :api_key) || config[:api_key]

    with {:ok, api_key} <- Support.fetch_api_key(api_key) do
      body = %{
        model: model,
        max_tokens: 4096,
        system: system_prompt,
        messages: [%{role: "user", content: user_prompt}]
      }

      request =
        Req.new(
          base_url: base_url,
          finch: Sentinel.Finch,
          receive_timeout: timeout,
          headers: [
            {"x-api-key", api_key},
            {"anthropic-version", @anthropic_version}
          ]
        )

      case Req.post(request, url: "/v1/messages", json: body) do
        {:ok, %Req.Response{status: 200, body: %{"content" => blocks}}} ->
          {:ok, extract_text(blocks)}

        {:ok, %Req.Response{status: status, body: body}} ->
          {:error, {:http_error, status, body}}

        {:error, reason} ->
          {:error, reason}
      end
    end
  end

  defp extract_text(blocks) do
    blocks
    |> Enum.filter(&(&1["type"] == "text"))
    |> Enum.map_join("", & &1["text"])
  end
end
