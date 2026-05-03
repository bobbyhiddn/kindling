-- src/systems/frame_clock.lua
-- Fixed-step logic clock. Drives `update_fn(LOGIC_DT)` at exactly 60Hz
-- regardless of render frame-rate, by accumulating real `dt` and consuming
-- it in whole logic ticks. Required for deterministic match playback
-- (see Phase 2 MCP `run_match` in the redesign doc, §7).
--
-- No `love.*` calls inside — pure accumulator math, headless-testable.

local C = require("src.data.constants")

local M = {}
M.__index = M

function M.new()
    local self = setmetatable({}, M)
    self.accumulator = 0.0
    self.logic_dt    = C.LOGIC_DT
    self.max_steps   = 5   -- spiral-of-death guard: cap catch-up per render frame
    self.tick        = 0   -- monotonic logic frame counter
    return self
end

-- Call once per render frame with the real `dt`; invokes `update_fn(LOGIC_DT)`
-- zero or more times to drain the accumulator. Returns the count of logic
-- ticks executed this call (useful for tests + perf logging).
function M:step(real_dt, update_fn)
    self.accumulator = self.accumulator + real_dt
    local steps = 0
    while self.accumulator >= self.logic_dt and steps < self.max_steps do
        update_fn(self.logic_dt)
        self.accumulator = self.accumulator - self.logic_dt
        self.tick        = self.tick + 1
        steps            = steps + 1
    end
    if steps >= self.max_steps then
        -- Drop accumulated lag — better to skip frames than to lock up.
        self.accumulator = 0.0
    end
    return steps
end

function M:reset()
    self.accumulator = 0.0
    self.tick        = 0
end

return M
