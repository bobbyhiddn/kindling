# `.claude/skills/love-platform/`

Engine-level skills for working with **LÖVE 11.5** itself — anything that
isn't specific to Kindling's gameplay. Think: `love.physics` quirks,
`conf.lua` tuning, asset pipeline conventions, `love.filesystem` sandbox
behavior, distribution / fused-binary layout, Steam Link gotchas, joystick
deadzone calibration.

This bucket is intentionally **empty at bootstrap**. Add a skill the moment
you hit a LÖVE-specific surprise that took longer than 30 minutes to figure
out. The triggering format mirrors the `superpowers` skill convention:

```
---
name: love-conf-tuning
description: Use when modifying conf.lua — covers what each module flag
             actually disables, the cost of vsync vs. uncapped, and the
             interaction between identity and love.filesystem.getSaveDirectory.
---

# (skill body)
```

Skills are markdown only — no YAML beyond the front-matter.

For Kindling-specific gameplay knowledge (frame data, state machine,
knockback formulas, AI strategies), see [`../kindling/`](../kindling/) instead.
