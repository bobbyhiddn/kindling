-- .luacheckrc — Kindling lint rules.
-- Run with: `luacheck src/ tests/ main.lua conf.lua`

std = "lua51+love"

-- Globals provided by LÖVE / vendored libs we expect to access bare.
read_globals = {
    "love",
    "lume",
    -- Vendored libs may expose globals (most return modules; listed defensively):
    "Class",   -- hump.class — when used as a global helper alias
}

globals = {
    -- Project-wide singletons (assigned in main.lua during love.load):
    "Game",
}

-- Conventions
max_line_length = 100
max_cyclomatic_complexity = 12
codes = true

-- Don't lint vendored deps — their style isn't ours to police.
exclude_files = {
    "lib/**/*.lua",
    ".vendor-tmp/",
    "build/",
}

-- Test files set up scratch globals freely; relax there.
files["tests/"] = {
    std = "lua51",
    globals = { "describe", "it", "before_each", "after_each", "assert" },
    max_line_length = 120,
}

-- Block direct math.random — all RNG must go through the seedable PRNG
-- (see redesign doc §7 determinism requirements). Use `Game.prng:random()`.
files["src/"] = {
    -- Re-enable once src/lib/prng.lua exists:
    -- read_globals = { math = { fields = { random = false } } },
}
