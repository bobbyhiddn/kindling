# Kindling

A local 2-player platform fighter built on **LÖVE 11.5** (Lua 5.1 / LuaJIT).
Fighters are sticks. Combat revolves around a two-tier **Core HP** system
(outer/inner) and a **Kindle** meter that fills on hits and powers specials.

> Engine port from a Godot 4 / GDScript spec — see
> `~/Documents/kindling-love2d-redesign.md` for the rationale and full design.

---

## Status

**Foundation only.** This commit set establishes the project skeleton,
tooling, vendored deps, and the first three headless-testable systems:

- `src/data/constants.lua` — physics + weight tables
- `src/systems/core_health.lua` — outer/inner core damage model (+ tests)
- `src/systems/kindle_system.lua` — meter fill/spend/decay (+ tests)
- `src/data/attacks.lua` — frame-data table for all 18 moves (+ schema test)

Fighters, FSM, knockback, hitbox manager, HUD, and stage are **not** wired
yet — see the punch list in [`CLAUDE.md`](CLAUDE.md).

---

## Run

```bash
# Headless tests (no LÖVE binary needed):
lua5.1 tests/run.lua

# Full game (requires LÖVE 11.5 installed):
love .
```

The window opens to a placeholder "Kindling — LÖVE2D" title screen.
Press `ESC` to quit.

---

## Layout

```
kindling/
├── main.lua / conf.lua     # LÖVE entry + window config (1280x720, vsync)
├── src/
│   ├── core/      systems/ data/         # imperative game code
│   ├── states/                            # per-fighter FSM (next session)
│   ├── characters/ stages/ ui/            # entities + render
├── lib/           # vendored: bump, hump, baton, lume
├── assets/        # sprites, sfx, music, fonts (placeholders)
├── tests/         # plain `lua` unit tests, no love at the seams
├── .claude/skills/                        # agent skill library
├── AGENTS.md / CLAUDE.md                  # routing for Claude/Codex/Cursor
```

See the redesign doc for the full directory plan (§1) and the foundational
module ports (§3).

---

## Tooling

- **Format:** `stylua src/ tests/ main.lua conf.lua` (4-space indent, 100 col)
- **Lint:**  `luacheck src/ tests/ main.lua conf.lua`
- **Tests:** `lua5.1 tests/run.lua` — hand-rolled runner; busted-compatible later

---

## Vendored libraries

| Lib    | Purpose                                | Source |
|--------|----------------------------------------|--------|
| bump   | AABB collision (hitboxes, walls)       | github.com/kikito/bump.lua |
| hump   | class, timer, vector, gamestate        | github.com/vrld/hump |
| baton  | unified keyboard + gamepad input       | github.com/tesselode/baton |
| lume   | tiny utility belt (lerp/clamp/etc.)    | github.com/rxi/lume |

All vendored under `lib/<name>/` with their original LICENSE preserved.
No LuaRocks at runtime.

---

## Architecture note

Kindling is **imperative + per-entity FSM** — direct method calls on each
fighter's `fsm:change("attack", payload)`. There is no message bus; we are
deliberately avoiding the Defold-style `msg.post()` indirection used in the
sister project Boss Spa, because frame-perfect fighting-game responsiveness
can't tolerate per-frame deferral. See `AGENTS.md` and the redesign doc §6.

---

*Every attack is a table, every frame is deterministic, every match is reproducible.*
