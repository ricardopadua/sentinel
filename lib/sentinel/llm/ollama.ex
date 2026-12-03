defmodule Sentinel.LLM.Ollama do
  @moduledoc """
  HTTP client for the Ollama chat API (`/api/chat`).
  """

  @behaviour Sentinel.LLM.Provider

  @default_base_url "http://localhost:11434"
  @default_model "codellama:7b"

  @impl true
  def chat(system_prompt, user_prompt, opts \\ []) do
    config = Application.get_env(:sentinel, :ollama, [])
    base_url = Keyword.get(opts, :base_url) || config[:base_url] || @default_base_url
    model = Keyword.get(opts, :model) || config[:model] || @default_model
    timeout = Keyword.get(opts, :timeout) || Sentinel.LLM.Support.default_timeout()

    body = %{
      model: model,
      messages: [
        %{role: "system", content: system_prompt},
        %{role: "user", content: user_prompt}
      ],
      stream: false,
      format: "json"
    }

    request = Req.new(base_url: base_url, finch: Sentinel.Finch, receive_timeout: timeout)

    case Req.post(request, url: "/api/chat", json: body) do
      {:ok, %Req.Response{status: 200, body: %{"message" => %{"content" => content}}}} ->
        {:ok, content}

      {:ok, %Req.Response{status: status, body: body}} ->
        {:error, {:http_error, status, body}}

      {:error, reason} ->
        {:error, reason}
    end
  end
end
