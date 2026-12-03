# Elixir-Specific Refactorings (14)

Transformations that only make sense because of features unique to Elixir
itself (not shared with Erlang or other functional languages).

| # | Refactoring | What to look for | Fix direction |
|---|---|---|---|
| 1 | **Pipeline using "with"** | Nested `if`/`case` used only to chain calls and bail out on the first failure | Rewrite as a `with pattern <- expr, ... do ... else ... end` chain |
| 2 | **Alias expansion** | `alias Foo.Bar.{Baz, Boom}` fused multi-alias making it harder to grep/see what's aliased | Split into separate `alias Foo.Bar.Baz` / `alias Foo.Bar.Boom` lines |
| 3 | **Transform nested "if" statements into a "cond"** | Elixir has no `else if`; deeply nested `if/else` chains standing in for it | Rewrite as a single `cond do ... end` |
| 4 | **Explicit a double boolean negation** | `not not condition` or `!!condition` patterns | Replace with a small named helper function (multi-clause) expressing intent |
| 5 | **Moving "with" clauses without pattern matching** | A `with` chain has a leading/trailing clause whose left side is `_` (matches anything) | Move a non-matching leading clause before the `with`; move a non-matching trailing clause into the `do` body |
| 6 | **Pipeline for database transactions** | An anonymous function passed to `Ecto.Repo.transaction/2` doing multiple dependent writes | Convert to an `Ecto.Multi` pipeline for composability/testability |
| 7 | **Transform "if" statements using pattern matching into a "case"** | `if match?(pattern, value) do ... else ... end` style checks | Rewrite as a `case value do pattern -> ...; _ -> ... end` |
| 8 | **Default value for an absent key in a map** | `if Map.has_key?(map, :k), do: map.k, else: default` | Replace with `Map.get(map, :k, default)` |
| 9 | **Defining a subset of a map** | Manually building a new map by accessing several keys one by one | Replace with `Map.take(map, [:k1, :k2, ...])` |
| 10 | **Generalise a process abstraction** | A `Task`/`Agent` being used beyond its intended purpose (long-lived, exchanging many messages, needs monitoring) | Convert to a `GenServer` with explicit `handle_call`/`handle_cast` |
| 11 | **Modifying keys in a map** | Manual `Map.get/2` + `Map.put/2` + `Map.delete/2` sequence just to rename a key | Replace with `Map.new/2` and a lambda that maps `{old_key, value}` pairs |
| 12 | **Remove redundant last clause in "with"** | The final clause of a `with` matches exactly the value the `with` would return anyway | Remove that clause, return the checked expression directly from `do` |
| 13 | **Replace "Enum" collections with "Stream"** | A pipeline with several chained `Enum.*` calls over a large/expensive collection, causing multiple full traversals | Swap `Enum` for `Stream` in the pipeline (materialize with `Enum.to_list/1` etc. at the end) |
| 14 | **Simplifying Ecto schema fields validation** | A manually maintained list of field names passed to `validate_required/2` | Replace with `__schema__(:fields)` (minus any excluded fields) |

See `examples/refactorings/elixir_specific.ex` for annotated before/after
code (Pipeline using "with", Transform nested if into cond, Generalise a
process abstraction, Default value for absent map key).
