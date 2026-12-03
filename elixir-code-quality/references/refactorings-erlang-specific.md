# Erlang-Specific Refactorings compatible with Elixir (11)

Refactorings tied to features of the shared BEAM/Erlang ecosystem (OTP,
typespecs, raw processes) that Elixir inherits.

| # | Refactoring | What to look for | Fix direction |
|---|---|---|---|
| 1 | **Typing parameters and return values** | Public function with no `@spec` | Add `@spec fun(type, type) :: return_type` |
| 2 | **Add type declarations and contracts** | The same tuple/map shape repeated across many `@spec`s | Define a named `@type` (with `@typedoc`) and reuse it in specs |
| 3 | **From meta to normal function application** | `Kernel.apply(Mod, :fun, [args])` where module/function/args are all known at compile time | Replace with a direct call `Mod.fun(args)` |
| 4 | **Introduce processes** | A single process (often a `GenServer`) becoming a bottleneck handling many independent, parallelizable units of work | Spawn a `Task`/child process per unit of work inside the handler |
| 5 | **Remove processes** | A process/`GenServer` introduced for "safety" but doing nothing concurrent or stateful | Replace with a plain module of functions |
| 6 | **Moving error-handling mechanisms to supervision trees** | Defensive `try/rescue`/`try/catch` around code that could just crash and be restarted | Remove the defensive code; put the process under a supervisor ("let it crash") |
| 7 | **Add a tag to messages** | Multiple message shapes sent/received on the same mailbox without any way to distinguish them cheaply | Add an identifying tag/atom to the message tuple |
| 8 | **Behaviour extraction** | The same function repeated with slightly different bodies across several modules, serving the same role | Extract a `@behaviour` (callback contract) and have each module implement it |
| 9 | **Behaviour inlining** | A `@behaviour` used by only one module, adding indirection with no real polymorphism benefit | Move the callback implementations directly into the behaviour definition module |
| 10 | **Register a process** | Code repeatedly passing around and using a raw PID for `send/2` | `Process.register/2` the PID under a name; send to the name instead |
| 11 | **Remove unnecessary calls to length/1** | `when length(list) > 0` or `when length(list) == 0` in a guard (O(n) just to check emptiness) | Replace with pattern matching: `def f([])` / `def f([_ | _])` |

See `examples/refactorings/erlang_specific.ex` for annotated before/after
code (Typing parameters, From meta to normal function application, Remove
unnecessary calls to length/1, Moving error-handling to supervision trees).
