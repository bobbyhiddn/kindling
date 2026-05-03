# AGENTS.md

> Top-level routing for any agent (Claude, Codex, Cursor, Gemini) entering this repo.

This is **Kindling**, a local 2-player platform fighter built on
**LÖVE 11.5 / Lua 5.1 (LuaJIT)**. The full design rationale is in
`~/Documents/kindling-love2d-redesign.md`; this file tells you how to act
inside the repo.

---

## Where to start

1. **Read [`CLAUDE.md`](CLAUDE.md)** for the *current* focus — the active
   milestone, what's done, what's next, what's deliberately deferred. That
   file changes as the project moves; trust it over any commit message.
2. **Skills live in [`.claude/skills/`](.claude/skills/)** — read the README
   in each subdirectory to see what's there. As of bootstrap there are two
   buckets:
   - `.claude/skills/love-platform/` — engine-level (LÖVE 11.5 quirks,
     `love.physics` notes, asset pipeline, conf.lua tuning). Empty until
     a real LÖVE-specific question demands a skill.
   - `.claude/skills/kindling/` — game-specific. First skill there is
     `frame-data.md` (how to add a new attack). Add new skills here as
     domain knowledge accretes (state machine, knockback, hitbox manager,
     stage layout, AI strategies, etc.).

---

## Architectural rules — non-negotiable

Kindling is **imperative + per-entity FSM**, with direct method calls.
It is **NOT** message-passing. Do not port patterns from the sister
project Boss Spa (Defold) into here.

| Pattern in Boss Spa (Defold) | Why it does NOT apply to Kindling |
|------------------------------|-----------------------------------|
| `msg.post("#sm", "transition", {to="rage"})` | Use `entity.fsm:change("rage", payload)` directly. No deferred message bus — fighting-game responsiveness can't tolerate the 1-frame indirection. |
| `go.factory()` for spawns | LÖVE has no scene graph. Use `stick_factory.spawn(player_id, weight)` returning a plain Lua entity inserted into a `world.entities` array. |
| `gui` nodes for HUD | Render directly in `love.draw` with `love.graphics.rectangle/print`. No GUI tree. |
| Collection proxies for level loading | `require("src.stages.hearth")` returns a stage table. No proxies. |

**Single source of truth on this divergence:** redesign doc §6 ("Boss Spa
Skill Reuse"). The *what* (state discipline, save schemas, audio buses)
ports between projects; the *how* (Defold messaging, GO factories, GUI nodes)
does not.

---

## Code conventions

- **Modules:** every file in `src/` returns a single Lua table — usually
  `local M = {}; ...; return M`. Constructors are `M.new(opts)`; methods
  hang off `M.__index = M`.
- **No `love.*` calls in `src/systems/` or `src/data/`** — those modules
  must be testable headless via `lua tests/run.lua`. Rendering and input
  belong in `src/characters/`, `src/states/`, and `src/ui/`.
- **No `math.random()` outside the seedable PRNG.** Determinism for
  Phase 2 MCP `run_match` requires all RNG to flow through one seeded
  instance (see redesign doc §7). The PRNG module isn't built yet; until
  it is, do not introduce new `math.random` calls.
- **dot-paths everywhere:** `require("src.systems.core_health")`,
  `require("lib.bump")`. Never relative `require("./foo")`.
- **Frame counts in attack tables are at 60Hz.** The fixed logic step
  is `LOGIC_DT = 1/60` — see `src/systems/frame_clock.lua`.
- **Style:** `stylua src/ tests/ main.lua conf.lua` (4-space indent,
  100-col). **Lint:** `luacheck` with the project `.luacheckrc`. Both
  must pass before commits.

---

## Tests

Tests live in `tests/` and run with **plain `lua5.1 tests/run.lua`** —
no LÖVE binary required. The runner is hand-rolled to keep the
zero-install promise; `busted` will be wired later but the spec syntax
the runner exposes is busted-compatible (`describe` / `it` / `assert`).

Adding a new system module? Write its spec in the same commit.
Modules that touch `love.*` cannot be unit-tested with this runner —
keep `love.*` out of the seam (split rendering off into a separate
file the spec doesn't `require`).

---

## Commit style

Conventional commits, present tense, lowercase scope:

```
feat(systems): add knockback formula with weight modifier
fix(states): clear hit_targets on attack state re-entry
chore(deps): bump baton to 1.0.4
docs(skills): expand kindling/frame-data.md with cancel-window guidance
test(core_health): cover overflow into inner core
```

One logical change per commit. Don't lump unrelated tweaks. Mirror the
Boss Spa playbook: small, semantically clean commits the code reviewer
can read like a story.

---

## What to do *first* in a fresh session

1. Read `CLAUDE.md` (current milestone + punch list).
2. Skim `.claude/skills/kindling/` for relevant domain knowledge.
3. Check `git log --oneline -10` to see what just landed.
4. If touching frame data → read `.claude/skills/kindling/frame-data.md`
   first; the schema is enforced by `tests/attack_data_spec.lua`.
5. If touching the FSM → read the state list and decision rationale in
   the redesign doc §3.6 *before* adding a state.

---

*Imperative. Deterministic. Per-entity. Direct calls.*
