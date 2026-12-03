defmodule Sentinel.LLM.Codex do
  @moduledoc """
  HTTP client for OpenAI-compatible chat completions (used for Codex/GPT
  coding models).
  """

  @behaviour Sentinel.LLM.Provider

  alias Sentinel.LLM.Support

  @default_base_url "https://api.openai.com/v1"
  @default_model "gpt-5-codex"

  @impl true
  def chat(system_prompt, user_prompt, opts \\ []) do
    config = Application.get_env(:sentinel, :codex, [])
    base_url = Keyword.get(opts, :base_url) || config[:base_url] || @default_base_url
    model = Keyword.get(opts, :model) || config[:model] || @default_model
    timeout = Keyword.get(opts, :timeout) || Support.default_timeout()
    api_key = Keyword.get(opts, :api_key) || config[:api_key]

    with {:ok, api_key} <- Support.fetch_api_key(api_key) do
      body = %{
        model: model,
        messages: [
          %{role: "system", content: system_prompt},
          %{role: "user", content: user_prompt}
        ],
        response_format: %{type: "json_object"}
      }

      request =
        Req.new(
          base_url: base_url,
          finch: Sentinel.Finch,
          receive_timeout: timeout,
          headers: [{"authorization", "Bearer " <> api_key}]
        )

      case Req.post(request, url: "/chat/completions", json: body) do
        {:ok,
         %Req.Response{
           status: 200,
           body: %{"choices" => [%{"message" => %{"content" => content}} | _]}
         }} ->
          {:ok, content}

        {:ok, %Req.Response{status: status, body: body}} ->
          {:error, {:http_error, status, body}}

        {:error, reason} ->
          {:error, reason}
      end
    end
  end
end
