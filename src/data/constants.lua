-- src/data/constants.lua
local M = {}

-- All velocities are pixels/second; LÖVE delta-time is seconds.
-- Frame counts assume the fixed 60 Hz logic tick (see frame_clock.lua).
M.WALK_SPEED                 = 300.0
M.RUN_SPEED                  = 500.0
M.GRAVITY                    = 1800.0
M.JUMP_VELOCITY              = -600.0    -- negative = upward in LÖVE coords
M.DOUBLE_JUMP_VELOCITY       = -550.0
M.FAST_FALL_MULT             = 1.6

M.HITSTUN_BASE_FRAMES        = 10
M.DI_INFLUENCE               = 15.0
M.INNER_CORE_KB_MULTIPLIER   = 1.5

-- Weight modifiers (lower = launched farther)
M.WEIGHT = {
    tinder   = 0.7,
    firewood = 1.0,
    hardwood = 1.4,
}

-- Logic tick
M.LOGIC_HZ                   = 60
M.LOGIC_DT                   = 1 / 60

return M
