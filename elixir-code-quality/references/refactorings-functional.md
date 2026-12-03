# Functional Refactorings compatible with Elixir (32)

Refactorings that lean on functional-language features: pattern matching,
pipes, higher-order functions, list comprehensions, recursion. This is the
largest category in the catalog (39% of all refactorings).

| # | Refactoring | What to look for | Fix direction |
|---|---|---|---|
| 1 | **Introduce pattern matching over a parameter** | A `case`/`cond`/`if` inside a function that just branches on one of the function's own parameters | Split into multiple function clauses, each matching the relevant pattern, ordered specific → generic |
| 2 | **Generalise a function definition** | Two+ functions with near-identical bodies except for one or two operations/values | Extract a higher-order function taking the varying parts as function parameters |
| 3 | **Turning anonymous into local functions (lambda lifting)** | The same `fn ... end` literal defined in multiple places | Extract into a named local function; replace lambdas with `&local_fun/N` |
| 4 | **Nested list functions to comprehension (deforestation)** | Chained `Enum.map/2 |> Enum.filter/2` (or nested) causing multiple traversals/intermediate lists | Replace with a single `for x <- list, condition, do: transform` comprehension |
| 5 | **Replace pipeline with a function** | A pipeline of built-in Enum/Stream calls that's equivalent to a single existing function | Replace the whole pipe with the single call (e.g. `Enum.into(Enum.map(...), %{})` → `Map.new/2`) |
| 6 | **From tuple to struct** | Plain tuples used as ad-hoc records (`{name, age, email}`) accessed positionally | Define a `defstruct` and use named fields |
| 7 | **Merging multiple definitions (tupling)** | Two+ functions computing related values from the same input, called together everywhere | Merge into one function returning a tuple of the results |
| 8 | **Transform a body-recursive function to a tail-recursive** | Recursive function whose recursive call isn't the last expression (`n + fib(n-1)`) | Rewrite with an accumulator parameter so the recursive call is in tail position |
| 9 | **Transform to list comprehension** | `Enum.map/2` or `Enum.filter/2` call that reads more naturally as a comprehension | Rewrite as `for` |
| 10 | **Remove single pipe** | A "pipeline" with only one `|>` (variable/0-arity call piped into one function) | Replace with a direct function call, drop the pipe |
| 11 | **Closure conversion** | An anonymous function capturing outer variables, defined/reused where it complicates testing/reuse | Convert captured variables into explicit parameters of the function |
| 12 | **Equality guard to pattern matching** | `def f(x) when x.status == :ok` extracting a field just to compare it | Match the value directly in the function head: `def f(%{status: :ok})` |
| 13 | **Improving list appending performance** | Repeated `list ++ [item]` in a loop/recursion (O(n) each time) | Prepend (`[item | list]`) and `Enum.reverse/1` once at the end |
| 14 | **Introduce Enum.map/2** | Manual recursion or comprehension rebuilding a list by applying the same function to each element | Replace with `Enum.map(list, &fun/1)` |
| 15 | **Splitting a definition** | One recursive function building several unrelated values into a tuple at once | Split into separate single-purpose recursive functions |
| 16 | **Struct field access elimination** | Multiple `struct.field` accesses spread through a function body | Bind to variables once (or destructure in the function head) |
| 17 | **Converts guards to conditionals** | Many function clauses differing only by guard, when a single clause + `cond`/`if` would be clearer | Merge into one clause with internal conditionals |
| 18 | **Widen or narrow definition scope** | An anonymous function nested inside a named function is complex enough to deserve its own name/tests | Promote it to a top-level named function (or the reverse: narrow an overly-exposed helper) |
| 19 | **Eliminate single branch** | `if`/`case`/`cond` where only one branch can ever actually occur | Remove the dead branch and the conditional wrapper |
| 20 | **Function clauses to/from case clauses** | Either many multi-clause function definitions that could collapse into one `case`, or vice versa | Convert one representation into the other, whichever reads clearer at that call count |
| 21 | **Inline macro** | A macro defined to do something a plain function or existing Elixir construct already does | Replace macro usage with the equivalent function/construct; delete the macro |
| 22 | **Replace function call with raw value in a pipeline start** | A pipeline that starts with `foo() |> ...` just to obtain a constant/simple value | Compute or literal the initial value directly, then start the pipe from it |
| 23 | **Convert nested conditionals to pipeline** | Nested `if`/`case` used purely to sequence dependent function calls and stop early on failure | Convert into a `|>` chain, adjusting function signatures/arity to pass state along |
| 24 | **List comprehension simplifications** | A `for` comprehension that does no real destructuring/filtering — just maps | Replace with `Enum.map/2` (or `Enum.filter/2`) for a more idiomatic reading |
| 25 | **Replacing recursion with a higher-level construct** | Manual recursive functions replicating `Enum.reduce/3`, `Enum.map/2`, etc. | Replace with the equivalent Enum/Stream call |
| 26 | **Simplifying pattern matching with nested structs** | A pattern deeply destructuring a nested struct when only the outer one is needed | Match only the outer struct; access inner fields as needed |
| 27 | **Static structure reuse** | The same literal list/tuple/map recreated on every call/iteration | Hoist it into a module attribute or a bound variable computed once |
| 28 | **Struct guard to matching** | `when is_struct(x, Foo)` used in a guard | Use direct struct pattern matching `%Foo{}` in the function head |
| 29 | **Transforming list appends and subtracts** | `Enum.concat/2` / `Enum.reject/2` used where the `++`/`--` operators are clearer for small lists | Replace with `Kernel.++/2` / `Kernel.--/2` |
| 30 | **Merging match expressions into a list pattern** | Several separate `x = ...` matches that could be one destructuring match | Merge into a single `[a, b, c] = list` style pattern |
| 31 | **Replace a nested conditional in a "case" statement with guards** | Nested `if`/`else` inside a `case` branch doing extra pattern checks | Move the check into a guard clause on that `case` branch |
| 32 | **Simplifying guard sequences** | Redundant guard conditions, e.g. `is_float(f) and f == 81.0` | Simplify to the minimal equivalent guard, e.g. `f === 81.0` |

See `examples/refactorings/functional.ex` for annotated before/after code
(pattern matching, generalise, lambda lifting, list comprehension,
tail-recursion, pipeline start).
