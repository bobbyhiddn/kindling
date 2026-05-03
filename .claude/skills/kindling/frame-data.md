---
name: kindling-frame-data
description: Use when adding, tuning, or removing an attack in src/data/attacks.lua. Covers the schema (startup/active/recovery/damage/kb_base/kb_scaling/kb_angle/kindle/kindle_cost/hitbox/tags), how the schema test validates entries, headless tuning workflow with lua tests/run.lua, and the common mistakes that break combat feel.
---

# Adding & tuning attacks (frame data)

> **Single source of truth:** `src/data/attacks.lua` is one big declarative table.
> Frame counts are at the **fixed 60Hz logic step** (`LOGIC_DT = 1/60`); never
> think in milliseconds. The redesign doc §3.4 + §4 is the canonical reference.

---

## TL;DR

To add a new move:

1. Add a key to the table in `src/data/attacks.lua` matching the schema below.
2. Run `lua5.1 tests/run.lua` — `attack_data_spec` validates schema across all moves.
3. The state that fires the move (e.g. `src/states/attack.lua`) calls
   `Attacks[move_name]` to get the table; no other glue is required.
4. If the move costs Kindle, the attack state's `enter` calls
   `owner.kindle:spend(atk.kindle_cost)` and aborts to `idle` if it returns false.

That's the full pipeline. There is no editor, no XML, no `.tres` — just a Lua table.

---

## Schema

Every entry in `src/data/attacks.lua` MUST have these fields:

| Field | Type | Meaning |
|-------|------|---------|
| `name` | string | Human-readable label, debug-only. Visible in logs and the future move-info HUD. |
| `startup` | int (frames) | Frames before the hitbox goes live. Inputs *cannot* re-cancel during startup. |
| `active` | int (frames) | Frames the hitbox is live and registers contacts. |
| `recovery` | int (frames) | Frames after `active` ends, no cancel. State exits to `idle`/`airborne` after. |
| `damage` | number | Added to opponent's `core_health.total_damage_pct` and routed into outer→inner core. |
| `kb_base` | number | Constant in the knockback formula: `kb = kb_base + damage% * kb_scaling`. |
| `kb_scaling` | number | Scales with target's accumulated damage% — this is what makes high-% hits launch. |
| `kb_angle` | number (degrees) | 0=right, 90=up, 180=left, 270=down. Multiplied by attacker facing. |
| `kindle` | number | Meter gained on hit. Half is also given to the target as a comeback subsidy. |
| `kindle_cost` | number | Required to fire. 0 for normals; specials are 10–25. |
| `hitbox` | table `{ox, oy, w, h}` | AABB offset from character origin. `ox` is signed; positive = "in front of" facing. |
| `tags` | table of strings | Free-form labels: `"jab" "tilt" "smash" "aerial" "spike" "killer" "anti-air" "iframes" "projectile" "counter" "recovery"`. Used by AI heuristics and HUD coloring. |

### Hitbox geometry

- `ox`, `oy` are offsets from the **character origin** (waist/center of the stick).
- The hitbox manager (`src/systems/hitbox_manager.lua`, future) flips `ox` by `owner.facing` (-1 or +1) so a single table definition covers both directions.
- LÖVE's Y axis is **down-positive**. `oy = -10` means "10px above origin"; `oy = 40` means "below origin" (e.g. for spikes).

### kb_angle & facing interaction

- `kb_angle` is measured **counter-clockwise from +X** in standard math convention,
  *as if attacker faces right*.
- The knockback module multiplies the resulting `vx` by `attacker_facing`
  (-1 left, +1 right). Y is inverted because LÖVE Y points down. So:
  - `kb_angle = 45` → up-and-forward (toward where attacker faces)
  - `kb_angle = 90` → straight up (true vertical, both facings)
  - `kb_angle = 135` → up-and-backward (e.g. Bair: hits behind you)
  - `kb_angle = 270` → straight down (spike)

---

## Schema validation

`tests/attack_data_spec.lua` enforces the schema on every key. A move with
a missing `kb_angle` or a string `damage` will **fail the test before it
ever runs in a match**.

The spec does roughly:

```lua
local A = require("src.data.attacks")
local REQUIRED = {
    "name", "startup", "active", "recovery",
    "damage", "kb_base", "kb_scaling", "kb_angle",
    "kindle", "kindle_cost",
}
for name, atk in pairs(A) do
    for _, k in ipairs(REQUIRED) do
        assert(atk[k] ~= nil, name .. " missing " .. k)
    end
    assert(type(atk.hitbox) == "table"
        and atk.hitbox.w and atk.hitbox.h,
        name .. " bad hitbox")
    assert(type(atk.tags) == "table",
        name .. " missing tags")
end
```

This is the floor — not the ceiling. Type and range checks (e.g.
`atk.startup >= 1`, `atk.kb_angle >= 0 and atk.kb_angle < 360`) belong in
the same spec; add them as you discover ways designers can shoot themselves
in the foot.

---

## Headless tuning workflow

Frame data tuning is a tight loop. The intended workflow:

```bash
# Edit src/data/attacks.lua — change kb_base on fsmash from 85 to 95.
$ vim src/data/attacks.lua

# Make sure the schema still passes.
$ lua5.1 tests/run.lua
[ok] attack_data_spec
[ok] core_health_spec
[ok] kindle_system_spec
3 specs ok / 0 failed

# Compute "would this kill?" without launching LÖVE:
$ lua5.1 -e '
  local A = require("src.data.attacks")
  local C = require("src.data.constants")
  local atk = A.fsmash
  local damage_pct = 80           -- target damage%
  local kb = atk.kb_base + damage_pct * atk.kb_scaling
  print(("fsmash @ %d%%: KB=%g"):format(damage_pct, kb))
'
fsmash @ 80%: KB=191
```

Once `src/systems/knockback.lua` lands, you can pipe the result through
the actual formula (with weight + inner-core multiplier) headlessly. Once
the Phase-2 MCP `run_match` tool exists (redesign doc §7), you can ask
an agent to play 100 deterministic CPU-vs-CPU matches before/after the
change and report the win-rate delta. Until then, the human-in-the-loop
workflow is: edit table → run schema test → boot game → fight → adjust.

---

## Specials & Kindle cost

Specials cost meter. The convention enforced by the attack state:

```lua
function Attack:enter(owner, prev, payload)
    self.attack = Attacks[payload.move]
    if self.attack.kindle_cost > 0
       and not owner.kindle:spend(self.attack.kindle_cost) then
        owner.fsm:change("idle")   -- not enough Kindle — fizzle silently
        return
    end
    -- ... rest of enter
end
```

**Implications when authoring a special:**

- Set `kindle_cost > 0` (currently 10/15/20/25).
- The `kindle` field is what the move *gives back* on hit. For specials,
  it's intentionally **less than the cost** — a missed special is a net
  meter loss, a hit special partially refunds.
- A counter / utility move with no damage (e.g. `down_special` Smolder)
  still goes through `spend` — paying meter is what triggers the effect.

---

## Tags — what they're for

Tags drive non-mechanical things (debug HUD coloring, AI strategy
heuristics, save/replay summaries). They're **not** parsed by the combat
engine — KB and damage come from the numeric fields.

Vocabulary so far:

- `"jab"` `"tilt"` `"smash"` — grounded normal classes
- `"aerial"` — anything fired from `aerial_attack` state
- `"special"` — costs Kindle
- `"projectile"` — spawns a separate hitbox entity (vs. attached to character)
- `"iframes"` — startup or active grants invulnerability (state must implement)
- `"counter"` — reactive move: only triggers a payload if hit during active
- `"finisher"` — final hit of a chain (e.g. jab3); for AI to recognize as a punish
- `"killer"` — designer-flagged "this should KO at high %"; AI heuristic only
- `"anti-air"` — designer hint for the hitbox geometry
- `"spike"` — `kb_angle ~= 270`; meteors

Add new tags as needed; just keep them lowercase, single-word, and
documented in this skill when they get reused across files.

---

## Common mistakes

These are the failure modes that have actually bitten people in the
parent-genre (Smash-likes) and spec authoring:

1. **Forgetting `kb_angle`'s LÖVE Y inversion.**
   The angle convention assumes math-class Y-up. Knockback module inverts
   it. If your "upward" attack sends people downward, you wrote `kb_angle = 270`
   when you meant `90`. Sanity check by reading the knockback module's
   `vy = -math.sin(angle_rad) * kb`.

2. **Frame totals that don't pass the eye test.**
   A jab is ~13 total frames (3+2+8). A smash is ~30+ (14+3+22). If your
   "fast" attack is 25 total frames, something's off. The published
   competitive-Smash heuristics:
   - Jab: 3-frame startup, ≤8 recovery
   - Tilt: 5–8 startup, 10–18 recovery
   - Smash: 10–16 startup, 18–28 recovery
   - Aerial: 5–12 startup, plus 8–12 *landing-lag* (handled separately)

3. **`kb_scaling` set too low → no kill power at high %.**
   The formula is `kb = kb_base + damage% * kb_scaling`. If `kb_scaling`
   is 0.3, even a target at 200% gets only `kb_base + 60` extra. Smash
   moves should sit at 1.0–1.3; killer aerials (Bair) at 1.0; jabs and
   tilts at 0.4–0.85.

4. **Hitbox `oy` confusion.**
   `oy = -40` is *above* the origin (think Utilt). `oy = 40` is *below*
   (Dair spike). If your Utilt hits the floor instead of overhead, your
   `oy` sign is wrong.

5. **Special with `kindle_cost = 0`.**
   That makes it a free spammable normal. If the move is intended as a
   special, give it cost 10 minimum. Conversely, a normal with cost > 0
   will silently fail to fire whenever the meter is empty — a designer
   trap.

6. **Adding a new key without updating `tests/attack_data_spec.lua`.**
   If you're adding a new *required* schema field (not just a new move),
   bump `REQUIRED` in the spec to include it. Otherwise old entries pass
   validation while missing the new field, and the bug surfaces only at
   runtime in `attack_state:update`.

7. **Double-hits in one swing.**
   Not a frame-data bug — it's a state-machine bug — but easy to confuse.
   The attack state holds `self.hit_targets[target] = true` to dedupe.
   If you author a multi-hit move (e.g. multi-hit Nair), you want to
   *clear* `hit_targets` between hit windows, OR design it as a single
   long active window with `kb_base` low enough that the dedupe is fine.

8. **Forgetting the comeback subsidy.**
   On hit, both attacker (`atk.kindle`) and target (`atk.kindle * 0.5`) gain
   meter. Don't disable the target subsidy "to make the move stronger" —
   it's load-bearing for matchup balance against zoner playstyles.

9. **Tuning `damage` without re-tuning `kb_base`.**
   Damage and KB scale independently. Doubling damage from 8 → 16 without
   changing `kb_base` will cause the move to *do more % per hit but kill
   later* — the high-% scaling now stacks faster, but the base launch is
   unchanged. Usually you want both to move together.

10. **Hitbox wider than the sprite.**
    `hitbox = {ox=0, oy=0, w=200, h=200}` will hit the entire stage at
    point-blank. The hitbox is the **gameplay truth**; the sprite is
    cosmetic. Match the hitbox to where the swing visually arrives,
    not where you wish it would.

---

## Cross-references

- Numeric reference for all current attacks: `src/data/attacks.lua`
- Schema enforcement: `tests/attack_data_spec.lua`
- Knockback formula: `src/systems/knockback.lua` (next session) + redesign doc §3.5
- Attack state semantics (active-frame loop, hit dedupe, cancels):
  `src/states/attack.lua` (next session) + redesign doc §3.6
- Constants (`INNER_CORE_KB_MULTIPLIER`, `WEIGHT[]`): `src/data/constants.lua`
- Logic clock (why frames not ms): `src/systems/frame_clock.lua`

---

*Frame data is the language Kindling speaks. Tune in the table, validate with
the spec, never guess at milliseconds.*
