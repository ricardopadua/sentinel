# Traditional Code Smells discussed by Elixir developers (12)

Fowler & Beck smells confirmed (via grey literature / GitHub mining) to
still matter in Elixir codebases, even without classes/inheritance.

| # | Smell | What to look for | Typical fix |
|---|---|---|---|
| 1 | **Comments** | Comments explaining *what* code does (instead of *why*), especially where `@doc`/`@moduledoc` would be more appropriate | Use `@doc`/`@moduledoc`, or make code self-explanatory (rename, extract function) and drop the comment |
| 2 | **Long Parameter List** | Functions with 4+ positional parameters, especially several of the same type | Group related params into a struct/map, or split the function |
| 3 | **Long Function** | Function body spans many lines / does many unrelated things | Extract sub-steps into named functions |
| 4 | **Primitive Obsession** | Raw floats/strings/tuples used to represent a domain concept (money, currency, coordinates) instead of a named type | Introduce a struct or `Protocol` for the concept |
| 5 | **Shotgun Surgery** | A small conceptual change (e.g. rename a field, tweak a rule) requires touching many unrelated modules/files | Consolidate the scattered logic into one place (module boundary, context) |
| 6 | **Duplicated Code** | The same/near-identical code block appears in 2+ places | Extract a shared function (see `Extract function`, `Folding against a function definition`) |
| 7 | **Feature Envy** | A function in module A mostly reads/manipulates data belonging to module B | Move the function (or the relevant part of it) into module B |
| 8 | **Divergent Change** | A single module changes for many unrelated reasons over time | Split the module along its distinct responsibilities |
| 9 | **Inappropriate Intimacy** | Two modules reaching deep into each other's internal data/structs | Introduce a clear public API between them; hide internals |
| 10 | **Large Class (Large Module)** | A module with a very large surface area / many unrelated public functions | Split into smaller, cohesive modules |
| 11 | **Speculative Generality** | Abstraction (behaviour, protocol, config option, extra parameter) built for a case that doesn't exist yet | Remove the unused generality until it's actually needed |
| 12 | **Switch Statements (Conditional on type field)** | A parameter carrying a "type" atom, dispatched via `case`/`cond` in multiple places, that grows every time a new type appears | Replace with `Protocol`-based polymorphism, one implementation per type |

See `examples/smells/traditional.ex` for annotated smelly/clean pairs.
