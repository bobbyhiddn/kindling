# CLAUDE.md

> Current focus and punch list. **Update this file as the project advances.**
> For repo-wide rules and architecture rationale, see [`AGENTS.md`](AGENTS.md).

---

## Current milestone: **MVP** (per redesign doc §5)

The goal is one playable stick fighter on one stage with all foundational
systems wired and a clean local-2P loop. Roughly:

- One playable stick — full moveset (3-jab combo, 3 tilts, 3 smashes,
  5 aerials, 4 specials) — frame data is **already in
  `src/data/attacks.lua`**, but no state consumes it yet.
- Movement: walk, run, jump, double jump, fast fall, dodge.
- Two-tier Core HP bar (outer/inner regions).
- Kindle gauge (fills on combat, decays out-of-combat, spends on specials).
- Knockback formula with inner-core 1.5× multiplier and weight-class divisor.
- One stage: **The Hearth** — 800-unit platform, 400-unit blast zone perimeter.
- Local 2-player on one machine.
- Keyboard + controller parity (baton bindings).
- HUD: per-player core bar, kindle gauge, percent number, stock count.
- Steam Link tested for remote co-op.

**Out of scope for MVP:** AI character generation, currency, multiple
characters, online (rollback) netcode. Those are Phase 2+.

---

## What's done (foundation commits)

- ✅ Project skeleton: `main.lua`, `conf.lua`, src tree, asset dirs
- ✅ Fixed-60Hz logic clock (`src/systems/frame_clock.lua`)
- ✅ Vendored libs in `lib/`: bump, hump, baton, lume
- ✅ `src/data/constants.lua` — physics + weight tables
- ✅ `src/systems/core_health.lua` + tests — outer/inner core damage model
- ✅ `src/systems/kindle_system.lua` + tests — meter fill/spend/decay
- ✅ `src/data/attacks.lua` + schema test — all 18 moves, frame-data validated
- ✅ Tooling: `.luacheckrc`, `stylua.toml`, `tests/run.lua` runner
- ✅ First skill: `.claude/skills/kindling/frame-data.md`

---

## Next session — punch list

**Build in this order** (each item depends on the prior; redesign doc §10 ordering):

1. **`src/systems/knockback.lua` + tests** — port the formula from §3.5.
   Pure math against `attack`, `attacker_facing`, and a `target` shape;
   no `love.*`. Tests should cover: base KB, damage scaling, inner-core
   1.5× multiplier, each weight class, angle-flip via facing, hitstun-frame
   formula edge cases.

2. **`src/systems/hitbox_manager.lua`** — wraps `lib.bump`. Provides
   `mgr:add(entity, hitbox)`, `mgr:remove(entity)`, `mgr:query(entity, hitbox_offset) → list of overlapping entities`. Discrete per-frame
   queries, no continuous dynamics.

3. **`src/states/state.lua` + `src/states/fsm.lua`** — base State and the
   FSM driver from redesign doc §3.6. `fsm:change(name, payload)` runs
   `exit → enter`; `fsm:on_hit(attack, attacker)` defers to the current
   state (which most-often transitions to `hitstun`).

4. **`src/characters/stick.lua` + `src/characters/stick_factory.lua` +
   `weight_classes.lua`** — entity shape: `vx`, `vy`, `facing`, `on_ground`,
   `core_health`, `kindle`, `fsm`, `hitbox_mgr`. Factory returns a stick
   for a given player slot + weight class.

5. **Individual states:** `idle`, `walk`, `run`, `jumpsquat`, `airborne`,
   `attack`, `aerial_attack`, `hitstun`, `launched`, `tumble`, `landing`,
   `dodge`, `ko`, `respawn`. Build `idle`, `walk`, `airborne`, `attack`
   first — they form the minimum loop. Defer `tumble`/`launched`/`dodge`
   until knockback feels right. See redesign doc §3.6 table for per-state
   semantics.

6. **`src/core/input_manager.lua`** — wrap `lib.baton` with the player-1
   and player-2 binding tables. Expose `:pressed("attack")`,
   `:get("move_x")` per player.

7. **`src/stages/hearth.lua`** — 800-unit platform geometry, 400-unit blast
   zone perimeter. Renders via `love.graphics.rectangle`; collision is
   inserted into the bump world by stage:load(world).

8. **`src/ui/hud.lua` + `core_bar.lua` + `kindle_gauge.lua`** — direct
   `love.graphics.print/rectangle`. No GUI library.

9. **`src/core/game_manager.lua`** — match state machine (intro → fight
   → ko-pause → respawn → ... → results), round timer, win condition.

10. **Wire it all in `main.lua`** — replace the placeholder draw with:
    `Game.stage:draw()`, `for _, e in ipairs(Game.entities) do e:draw() end`,
    `Game.hud:draw()`. Move logic into the FrameClock callback.

After that, MVP polish: sprite atlas, SFX, the KO ignition burst, audio
busses, pause menu, results screen.

---

## Hard rules — re-read before coding

- **Imperative, not message-passing.** Direct method calls on the FSM.
  Never introduce a deferred event bus. (See `AGENTS.md` for the table.)
- **No `love.*` in `src/systems/` or `src/data/`.** Tests must run with
  `lua5.1 tests/run.lua`.
- **No `math.random()` in `src/`.** Use `Game.prng:random()` once that
  module exists; until then, simply don't add randomness.
- **Frame counts are 60Hz.** `LOGIC_DT = 1/60`. If you find yourself
  thinking in milliseconds, stop and translate.

---

## Open design questions (carried; defer until MVP plays)

1. **Blaze Mode** at 100% Kindle — buff (passive damage boost) or super
   (one-shot powerful attack)?
2. **Edge grabbing** vs. wall jumps only? Lean *no edge grab* for MVP.
3. **Outer Core regen?** Probably no — permanent damage is simpler.
4. **Rollback netcode (Phase 3?)** — `bgnet` or roll our own. Steam Link
   covers near-term remote play.

---

*The next agent in: build knockback first, then the FSM. Systems below it work.*
