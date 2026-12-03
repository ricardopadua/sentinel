defmodule Sentinel.Source do
  @moduledoc """
  Resolves a path (file or directory) into a list of `{filename, code}`
  sources to be analyzed.
  """

  @extensions ~w(.ex .exs)

  @spec resolve(String.t()) :: {:ok, [{String.t(), String.t()}]} | {:error, term()}
  def resolve(path) do
    cond do
      File.regular?(path) ->
        with {:ok, content} <- File.read(path) do
          {:ok, [{path, content}]}
        end

      File.dir?(path) ->
        sources =
          path
          |> Path.join("**/*")
          |> Path.wildcard()
          |> Enum.filter(&(File.regular?(&1) and Path.extname(&1) in @extensions))
          |> Enum.sort()
          |> Enum.flat_map(fn file ->
            case File.read(file) do
              {:ok, content} -> [{file, content}]
              {:error, _reason} -> []
            end
          end)

        {:ok, sources}

      true ->
        {:error, :enoent}
    end
  end
end
