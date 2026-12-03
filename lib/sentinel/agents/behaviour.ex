defmodule Sentinel.Agents.Behaviour do
  @moduledoc """
  Common contract for all analysis agents: an identifying name, the base
  system prompt, and any extra per-analysis context to inject based on the
  code being reviewed (e.g. skill reference tables picked for that code).
  """

  @callback agent_name() :: atom()
  @callback system_prompt() :: String.t()
  @callback context_for(code :: String.t()) :: String.t()
end
