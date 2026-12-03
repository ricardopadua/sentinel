defmodule Sentinel.Agents.Base do
  @moduledoc """
  Generic GenServer used by the analysis agents.

  Each concrete agent runs as its own process (individually supervised
  under `Sentinel.Agents.Supervisor`) and only needs to implement
  `Sentinel.Agents.Behaviour` — everything else (calling the LLM,
  parsing the response) is shared here.
  """

  defmacro __using__(_opts) do
    quote do
      use GenServer
      @behaviour Sentinel.Agents.Behaviour

      def start_link(opts \\ []) do
        GenServer.start_link(__MODULE__, opts, name: __MODULE__)
      end

      @doc """
      Analyzes `code` (from `file`) using this agent.
      Returns `{:ok, [%Sentinel.Finding{}]}` or `{:error, reason}`.
      """
      def analyze(code, file, opts \\ []) do
        timeout = Keyword.get(opts, :timeout, 120_000)
        GenServer.call(__MODULE__, {:analyze, code, file, opts}, timeout)
      end

      @impl true
      def init(_opts), do: {:ok, %{}}

      @impl true
      def handle_call({:analyze, code, file, opts}, _from, state) do
        result =
          Sentinel.Agents.Base.run_analysis(
            agent_name(),
            system_prompt(),
            context_for(code),
            code,
            file,
            opts
          )

        {:reply, result, state}
      end

      defoverridable init: 1
    end
  end

  alias Sentinel.Finding
  alias Sentinel.LLM

  @doc false
  @spec run_analysis(atom(), String.t(), String.t(), String.t(), String.t(), keyword()) ::
          {:ok, [Finding.t()]} | {:error, term()}
  def run_analysis(agent_name, system_prompt, context, code, file, opts \\ []) do
    user_prompt = build_user_prompt(file, code, context)

    with {:ok, content} <- LLM.chat(system_prompt, user_prompt, opts),
         {:ok, maps} <- decode_findings(content) do
      {:ok, Finding.from_llm_maps(maps, agent_name, file)}
    end
  end

  defp build_user_prompt(file, code, context) do
    """
    #{context_block(context)}Analyze the Elixir file below (#{file}) and respond ONLY with a JSON
    object in the exact shape {"findings": [...]}, with no text outside the
    JSON and no extra keys. Each item in "findings" must have the fields:
    "severity" (critical|high|medium|low), "line" (integer or null),
    "category" (short string), "message" (string) and "suggestion" (string
    or null). If there is nothing to report, respond with {"findings": []}.

    ```elixir
    #{code}
    ```
    """
  end

  defp context_block(""), do: ""
  defp context_block(context), do: context <> "\n\n"

  defp decode_findings(content) do
    case Jason.decode(content) do
      {:ok, list} when is_list(list) ->
        {:ok, list}

      {:ok, %{} = map} ->
        extract_findings_list(map)

      {:ok, other} ->
        IO.inspect(other)
        {:error, :unexpected_json_shape}

      {:error, reason} ->
        {:error, {:invalid_json, reason}}
    end
  end

  # Local models don't always follow the requested key name to the letter
  # (e.g. responding with "issues" instead of "findings"), so we accept the
  # first list value found in the object.
  defp extract_findings_list(map) do
    case Enum.find_value(map, fn {_key, value} -> is_list(value) and value end) do
      list when is_list(list) ->
        {:ok, list}

      other ->
        IO.inspect(other)
        {:error, :unexpected_json_shape}
    end
  end
end
