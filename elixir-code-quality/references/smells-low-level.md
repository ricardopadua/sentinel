# Low-Level Concerns Elixir-Specific Code Smells (9)

Smaller-granularity smells affecting a single function/expression rather
than overall module design.

| # | Smell | What to look for | Why it hurts | Typical fix |
|---|---|---|---|---|
| 1 | **Dynamic Atom Creation** | `String.to_atom/1` (not `to_existing_atom/1`) called on untrusted/user-supplied input | Atoms are never garbage collected and are capped (~1,048,576 on BEAM); attacker-controlled input can exhaust the atom table (DoS) | Use `String.to_existing_atom/1`, or avoid converting to atoms at all (use strings/maps with string keys) |
| 2 | **Working with Invalid Data** | A function deep in the call stack doing its own ad-hoc validation of "should already be valid" data, instead of validating once at the boundary | Errors surface far from their cause, confusing users/callers; validation logic duplicated | Validate as close to the input boundary (e.g. Ecto changeset, API layer) as possible; trust validated data internally |
| 3 | **Unnecessary Macros** | `defmacro` used where a plain function, `defstruct`, or existing language construct would do | Macros are harder to read, debug, and test than functions; slower compilation | Replace with a plain function/struct unless compile-time code generation is genuinely required |
| 4 | **Accessing Non-Existent Map/Struct Fields** | `map.some_key` or `map[:some_key]` on a dynamic/loosely-typed map where the key may not exist | `Map.get/2`-style access silently returns `nil`, `.field` on a plain map raises `KeyError` — both are easy to misuse ambiguously | Use `Map.fetch/2` (returns `{:ok, v} | :error`) or `Map.fetch!/2` when the key must exist, with explicit handling |
| 5 | **Alternative Return Types** | A function whose return shape changes drastically depending on a parameter value (e.g. sometimes a list, sometimes a tuple, sometimes `nil`) | Forces every caller to branch on the parameter to know what shape to expect | Split into separate functions with a single, predictable return type each |
| 6 | **Complex Branching** | A function handling many different error/edge cases inline with nested conditionals | High cyclomatic complexity, hard to test all paths | Extract each branch into its own function; consider `with` for the happy-path chain |
| 7 | **Complex else Clauses in "with"** | A `with` statement whose `else` block flattens many unrelated error patterns into one big block | The `else` block grows unboundedly as new error cases are added, becoming a dumping ground | Handle related errors closer to their source, or split into a helper function that normalizes errors before the `with` |
| 8 | **Modules with Identical Names** | Two modules with the same name defined in different files/namespaces (e.g. via macros or nested apps) | Only one can be loaded; silent shadowing causes hard-to-debug behavior | Rename one; ensure module names are unique across the whole load path |
| 9 | **Speculative Assumptions** | Code that assumes an invariant it never actually enforces/checks (expects a crash "for safety" but the crash-triggering condition was silently normalized away earlier) | The intended fail-fast/"let it crash" behavior silently never fires | Explicitly validate/assert the assumption, or remove the false safety net |

See `examples/smells/low_level.ex` for annotated smelly/clean pairs
(Dynamic atom creation, Accessing non-existent map fields, Complex else
clauses in with, Complex branching).
