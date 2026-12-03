import Config

config :sentinel, :llm,
  provider: System.get_env("LLM_PROVIDER", "ollama"),
  timeout: 300_000

config :sentinel, :ollama,
  base_url: System.get_env("OLLAMA_BASE_URL", "http://localhost:11434"),
  model: System.get_env("OLLAMA_MODEL", "codellama:7b")

config :sentinel, :claude,
  api_key: System.get_env("ANTHROPIC_API_KEY"),
  base_url: System.get_env("ANTHROPIC_BASE_URL", "https://api.anthropic.com"),
  model: System.get_env("CLAUDE_MODEL", "claude-sonnet-4-5")

config :sentinel, :codex,
  api_key: System.get_env("OPENAI_API_KEY"),
  base_url: System.get_env("OPENAI_BASE_URL", "https://api.openai.com/v1"),
  model: System.get_env("CODEX_MODEL", "gpt-5-codex")
