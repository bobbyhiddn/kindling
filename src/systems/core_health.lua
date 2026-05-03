-- src/systems/core_health.lua
local M = {}
M.__index = M

function M.new(opts)
    opts = opts or {}
    local self = setmetatable({}, M)
    self.outer_core_max     = opts.outer_core_max or 50.0
    self.inner_core_max     = opts.inner_core_max or 50.0
    self.outer_core         = self.outer_core_max
    self.inner_core         = self.inner_core_max
    self.total_damage_pct   = 0.0
    return self
end

function M:take_damage(amount)
    self.total_damage_pct = self.total_damage_pct + amount
    if self.outer_core > 0 then
        local overflow = math.max(0, amount - self.outer_core)
        self.outer_core = math.max(0, self.outer_core - amount)
        if overflow > 0 then
            self.inner_core = math.max(0, self.inner_core - overflow)
        end
    else
        self.inner_core = math.max(0, self.inner_core - amount)
    end
end

function M:is_inner_core_exposed()
    return self.outer_core <= 0
end

function M:get_knockback_multiplier()
    return self:is_inner_core_exposed() and 1.5 or 1.0
end

function M:is_dead()
    return self.inner_core <= 0
end

function M:reset()
    self.outer_core       = self.outer_core_max
    self.inner_core       = self.inner_core_max
    self.total_damage_pct = 0.0
end

return M
