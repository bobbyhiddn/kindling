-- src/systems/kindle_system.lua
local M = {}
M.__index = M

function M.new(opts)
    opts = opts or {}
    local self = setmetatable({}, M)
    self.kindle_max         = opts.kindle_max or 100.0
    self.kindle_decay_rate  = opts.kindle_decay_rate or 2.0   -- per second
    self.kindle_decay_delay = opts.kindle_decay_delay or 3.0  -- seconds
    self.kindle             = 0.0
    self.time_since_combat  = 0.0
    return self
end

function M:add(amount)
    self.kindle = math.min(self.kindle_max, self.kindle + amount)
    self.time_since_combat = 0.0
end

function M:spend(amount)
    if self.kindle >= amount then
        self.kindle = self.kindle - amount
        return true
    end
    return false
end

function M:can_afford(amount)
    return self.kindle >= amount
end

function M:update(dt)
    self.time_since_combat = self.time_since_combat + dt
    if self.time_since_combat > self.kindle_decay_delay then
        self.kindle = math.max(0, self.kindle - self.kindle_decay_rate * dt)
    end
end

function M:reset()
    self.kindle = 0.0
    self.time_since_combat = 0.0
end

return M
