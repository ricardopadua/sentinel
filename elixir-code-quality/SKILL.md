---
name: elixir-code-quality
description: Analyze Elixir (.ex/.exs) code to identify refactoring opportunities and code smells, based on the empirical catalogs from Vegi & Valente (2025, "Understanding refactorings in Elixir functional language", 82 refactorings) and Vegi & Valente (2023, "Understanding code smells in Elixir functional language", 35 code smells). Use this skill whenever the user asks to review, audit, lint, clean up, improve, or refactor Elixir code, wants a code-quality/code-review report for an Elixir file or module, mentions "code smells", "refactoring opportunities", "idiomatic Elixir", or asks "what's wrong with this Elixir code" / "how can I improve this Elixir module" — even if they don't use the words "smell" or "refactor" explicitly.
---

# Elixir Code Quality (Refactorings & Code Smells)

This skill helps LLM review Elixir source code and point out concrete,
named refactoring opportunities and code smells, using two empirically
validated catalogs instead of generic advice:

- **82 refactorings** for Elixir, split into 4 categories: Traditional (25),
  Functional (32), Erlang-Specific (11), Elixir-Specific (14).
- **35 code smells** for Elixir, split into 3 categories: Traditional (12),
  Design-Related (14), Low-Level Concerns (9).

Both catalogs come from peer-reviewed empirical studies that mined GitHub
repositories, literature, and developer surveys — so the items here reflect
what real Elixir developers actually consider relevant/prevalent, not just
theory.

## When to use this skill

- The user pastes or uploads Elixir code and asks for a review, audit,
  cleanup, or "what can be improved here".
- The user asks specifically about code smells or refactoring opportunities
  in Elixir.
- The user wants to make code "more idiomatic" Elixir.
- The user is building or improving a linter/static-analysis tool for Elixir.

## Workflow

1. **Get the code.** If a file was uploaded, read it. If pasted inline, use
   it directly.
2. **Load the right reference tables.** Don't load everything blindly —
   pick based on what the code looks like:
   - Nested `if`/`case`/`cond`, multi-clause functions, recursion, pipes,
     `Enum`/`Stream` calls → `references/refactorings-functional.md`
   - `with`, `Agent`/`Task`/`GenServer`, Ecto, `alias` → `references/refactorings-elixir-specific.md`
   - `@spec`, `@type`, `apply/3`, raw `spawn`/`send`/`receive`, supervisors → `references/refactorings-erlang-specific.md`
   - Generic duplication, naming, long functions/params, dead code → `references/refactorings-traditional.md`
   - For code smells, load `references/smells-design-related.md` and
     `references/smells-low-level.md` for Elixir-specific issues, and
     `references/smells-traditional.md` for generic OO-derived smells that
     still apply to Elixir.
   - The `examples/` directory has runnable-looking `.ex` files with
     **BEFORE/AFTER** (for refactorings) or **SMELLY/CLEAN** (for smells)
     code pairs, tagged with the exact catalog name in a comment. Open the
     relevant example file(s) when you want to double-check the shape of a
     transformation or quote a short before/after snippet in your answer.
3. **Match patterns, don't force-fit.** Only report a refactoring/smell if
   the code genuinely exhibits the pattern described. Prefer a short,
   accurate list over an exhaustive list padded with weak matches.
4. **Report findings** grouped by severity/impact, referencing the catalog
   name exactly (e.g. "Introduce pattern matching over a parameter",
   "Using App Configuration for Libraries"), with:
   - the category (Traditional / Functional / Elixir-Specific /
     Erlang-Specific for refactorings; Traditional / Design-Related /
     Low-Level for smells),
   - a 1-2 sentence explanation of *why* it matters here (grounded in the
     actual code, not generic boilerplate),
   - a small before/after snippet using the user's own code when possible
     (fall back to the matching example in `examples/` only for illustration).
5. If asked to actually **apply** a refactoring, do it directly in the code
   and briefly name which catalog refactoring you applied.

## Prioritization heuristic (from the survey data)

When several issues are found and the user wants "what should I fix first",
prioritize using this order (backed by developer survey relevance/prevalence
scores in the original studies):

1. **High relevance + high prevalence** refactorings/smells — the "mean"
   winners: `Extract function`, `Pipeline using "with"`, `Extract constant`,
   `Remove dead code`, `Extract expressions`, `Transform nested "if"
   statements into a "cond"`, `Rename an identifier`, `Moving a definition`.
   On the smell side: `Working with Invalid Data`, `Shotgun Surgery`,
   `Complex Branching`.
2. Elixir-Specific and Erlang-Specific items (lower generality but highest
   average relevance among categories — they tend to reveal real design
   issues, not just style).
3. Functional refactorings (largest category, very common but individually
   more "mid" relevance).
4. Remaining Traditional items.

## Reference index

| File | Contents |
|---|---|
| `references/refactorings-traditional.md` | 25 Fowler-style refactorings compatible with Elixir |
| `references/refactorings-functional.md` | 32 refactorings using pattern matching, pipes, HOFs, list comprehensions, recursion |
| `references/refactorings-elixir-specific.md` | 14 refactorings unique to Elixir (`with`, Agents/Tasks/GenServer, Ecto, aliasing) |
| `references/refactorings-erlang-specific.md` | 11 refactorings from the shared BEAM/Erlang ecosystem (typespecs, OTP, processes) |
| `references/smells-traditional.md` | 12 Fowler-style smells discussed by Elixir developers |
| `references/smells-design-related.md` | 14 Elixir-specific smells affecting larger code structures |
| `references/smells-low-level.md` | 9 Elixir-specific smells affecting small/local code structures |
| `examples/refactorings/*.ex` | Before/after Elixir snippets per refactoring category |
| `examples/smells/*.ex` | Smelly/clean Elixir snippets per smell category |

## Sources

- Vegi, L.F.M.; Valente, M.T. "Understanding refactorings in Elixir
  functional language." Empirical Software Engineering 30, 108 (2025).
- Vegi, L.F.M.; Valente, M.T. "Understanding code smells in Elixir
  functional language." Empirical Software Engineering 28, 102 (2023).
- Public catalog repo referenced by the authors: https://github.com/lucasvegi/Elixir-Refactorings
  and https://github.com/lucasvegi/Elixir-Code-Smells
