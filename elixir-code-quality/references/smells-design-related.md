# Design-Related Elixir-Specific Code Smells (14)

Smells affecting larger chunks of code / module or library design, unique
to Elixir's idioms. Elixir-specific smells trended *higher* average
relevance than traditional ones in the developer survey.

| # | Smell | What to look for | Why it hurts | Typical fix |
|---|---|---|---|---|
| 1 | **Using App Configuration for Libraries** | A library function reads `Application.fetch_env!/2` / `Application.get_env/2` for a value that should just be a function argument | Forces one global config for all callers; breaks under umbrella apps/releases/tests | Pass the value as a function parameter (with a sensible default) |
| 2 | **Using Exceptions for Control-Flow** | Public library functions that `raise` for expected, recoverable conditions instead of returning `{:error, reason}` | Forces clients into `try/rescue` for normal flow, which is non-idiomatic in Elixir/OTP | Return tagged tuples (`{:ok, _} / {:error, _}`); offer a `!` variant that raises only for exceptional cases |
| 3 | **Code Organization by Process** | A module wraps plain, non-concurrent logic inside a `GenServer`/process purely to "organize" it, with no real concurrency/state need | Forces every client to deal with message passing for no benefit; adds a bottleneck | Convert to a plain module of functions |
| 4 | **Unsupervised Process** | A library spawns processes (`spawn`, `Task.start`, `GenServer.start`) outside of any supervision tree | Client apps can't control restart/shutdown behavior of the library's processes | Let the client supervise it (accept a supervisor / return a child spec) instead of self-starting |
| 5 | **"Use" Instead of "Import"** | `use SomeModule` where only a couple of functions are actually needed | `use` injects arbitrary code/macros (`__using__/1`), creating tight, opaque coupling | Replace with `import SomeModule, only: [...]` if no macro injection is actually required |
| 6 | **Compile-Time Global Configuration** | A module attribute (`@some_config value`) used to configure behavior that should be runtime-configurable | Value gets baked in at compile time; can't be changed without recompiling | Move the configuration to a runtime source (function argument, `Application.get_env/2` read at call time) |
| 7 | **Complex Extractions in Clauses** | A multi-clause function destructures many struct/map fields in its head, some used only in the body, some only in guards | Hard to tell which extracted values matter for dispatch vs. just for computation | Extract in the head only what's needed for guards/pattern matching; destructure the rest inside the body |
| 8 | **Large Code Generation by Macros** | A macro (`defmacro`) that expands into a large amount of generated code | Slows compilation, produces confusing stack traces, hides real logic | Replace with a regular function or a smaller/more targeted macro |
| 9 | **Unrelated Multi-Clause Function** | A function with many clauses combining unrelated guards and patterns, hard to read as one coherent "function" | Readers can't tell what the function does at a glance; easy to introduce bugs when adding clauses | Split into smaller functions with clear, related responsibilities |
| 10 | **Agent Obsession** | Direct `Agent.get/2`/`Agent.update/2` calls to the same Agent scattered across many unrelated modules | No single place owns the state's invariants | Centralize access behind a dedicated module with a clear API |
| 11 | **Data Manipulation by Migration** | An `Ecto.Migration` module both changes the schema *and* transforms/backfills existing data rows | Data manipulation in migrations is hard to test, re-run, or roll back safely | Move data manipulation to a separate mix task / script, keep migrations schema-only |
| 12 | **GenServer Envy** | Code using `Task`/`Agent` but manually reimplementing GenServer-like message handling around it | Misuses the simpler abstraction; loses the built-in OTP guarantees of GenServer | Convert to an actual `GenServer` (see `Generalise a process abstraction`) |
| 13 | **Large Messages** | Processes exchanging very large payloads (e.g. entire large structs/binaries) frequently via `send`/`GenServer.call` | Copies large data between process heaps repeatedly, hurting performance | Pass references/IDs and fetch data on demand, or restructure the message |
| 14 | **Untested Polymorphic Behaviors** | A function typed to accept any implementation of a `Protocol`, but with no guard/test covering multiple concrete types | Silent breakage when a new type is added without matching implementation | Add guards or tests exercising each concrete protocol implementation |

See `examples/smells/design_related.ex` for annotated smelly/clean pairs
(App config for libraries, Exceptions for control-flow, Code organization
by process, "Use" instead of "Import", Complex extractions in clauses).
