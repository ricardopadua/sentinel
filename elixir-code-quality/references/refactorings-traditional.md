# Traditional Refactorings compatible with Elixir (25)

Fowler & Beck style refactorings that remain compatible with Elixir even
though it has no classes/inheritance. Ordered roughly by how often they
were found in sources (higher = more prevalent/important to know).

| # | Refactoring | What to look for in code | Fix direction |
|---|---|---|---|
| 1 | **Rename an identifier** | Module/function/variable/macro/field names that don't convey intent (`x`, `tmp`, `do_stuff`, `Helper2`) | Rename to a name a stranger would understand; update all call sites |
| 2 | **Extract function** | A block inside a function that has its own clear sub-purpose (often preceded by a comment explaining it) | Pull the block into a well-named private/public function, call it from the original site |
| 3 | **Folding against a function definition** | Expression(s) duplicated somewhere that already match the body of an existing function | Replace the duplicated expression with a call to the existing function |
| 4 | **Moving a definition** | A function/macro used mostly by another module, or misplaced given cohesion | Move the definition to the module where it's most cohesive/used |
| 5 | **Add or remove a parameter** | Callers need more/less info than the function currently takes | Change the function's arity and update call sites |
| 6 | **Inline function** | A trivial one-line function only called once or that just forwards to another call, adding no clarity | Replace all calls with the function body; delete the function |
| 7 | **Remove dead code** | Functions, clauses, or `@moduledoc`/private helpers never referenced anywhere | Delete them |
| 8 | **Introduce a temporary duplicate definition** | Mid-migration state: want to test a new implementation before fully replacing the old one | Add a parallel new function; swap callers once validated; then delete the old one |
| 9 | **Grouping parameters in tuple** | A function takes several parameters that are always passed together / conceptually one unit | Group them into a tuple (or struct) parameter |
| 10 | **Extract expressions** | A large, hard-to-parse inline expression (deeply nested calls/arithmetic) | Bind sub-expressions to well-named variables first |
| 11 | **Reorder parameter** | Parameter order doesn't group related concepts, hurting pipe-ability or readability | Reorder so the "pipeable" subject is first, related args are adjacent |
| 12 | **Remove import attributes** | `import Foo` used for only 1-2 calls, obscuring where functions come from | Remove the `import`, use fully-qualified calls (`Foo.bar/1`) |
| 13 | **Remove nested conditional statements in function calls** | `case ... end` passed as an argument just to compute `true`/`false` | Replace with a direct `===` / boolean comparison |
| 14 | **Extract constant** | Magic numbers/strings repeated or unexplained inline (`if retries > 3`) | Extract to a `@module_attribute` with a descriptive name |
| 15 | **Introduce import** | Fully-qualified calls to the same module repeated many times, hurting readability | Add `import Module, only: [...]` and drop the prefix |
| 16 | **Splitting a large module** | A module with many unrelated responsibilities / very long file | Split into cohesive smaller modules |
| 17 | **Temporary variable elimination** | A variable that only stores a value to immediately return it or pass it once | Inline the expression directly into the return / call site |
| 18 | **Introduce overloading** | Same operation needed for slightly different input shapes, forcing internal branching | Define an additional function clause (same name, different arity or pattern) |
| 19 | **Transform "unless" with negated conditions into "if"** | `unless not condition do ... end` or double negation via `unless` | Rewrite as `if condition do ... end` |
| 20 | **Group case branches** | A `case` with many branches, some of which share identical bodies and could be logically partitioned | Split into multiple smaller `case`/function-clause groups |
| 21 | **Move expression out of case** | The same trailing expression is repeated at the end of every branch of a `case` | Move that expression after/outside the `case` |
| 22 | **Move file** | Elixir source file physically located in the wrong directory relative to project convention | Move file to match module namespace/`lib` conventions |
| 23 | **Reducing a boolean equality expression** | `x == :a or x == :b or x == :c` | Rewrite using `x in [:a, :b, :c]` |
| 24 | **Replace conditional with polymorphism via Protocols** | A function with a big `case`/`cond` branching on a data-type tag | Define an Elixir `Protocol` and implement it per type |
| 25 | **Simplifying checks by using truthness condition** | `if is_nil(x), do: default, else: x` | Rewrite as `x || default` |

See `examples/refactorings/traditional.ex` for annotated before/after code
for the highest-prevalence items (Rename, Extract function, Extract
constant, Extract expressions, Grouping parameters, Reducing boolean
equality, Simplifying via truthness).
