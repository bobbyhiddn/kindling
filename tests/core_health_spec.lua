-- tests/core_health_spec.lua
local CoreHealth = require("src.systems.core_health")

local function fresh(opts) return CoreHealth.new(opts) end

return {
    {
        name = "CoreHealth: take_damage",
        tests = {
            {
                name = "subtracts from outer core first",
                fn = function()
                    local ch = fresh()
                    ch:take_damage(10)
                    assert(ch.outer_core == 40, "outer should be 40, got " .. ch.outer_core)
                    assert(ch.inner_core == 50, "inner unchanged, got " .. ch.inner_core)
                    assert(ch.total_damage_pct == 10, "pct accumulated")
                end,
            },
            {
                name = "overflows into inner core when outer breaks",
                fn = function()
                    local ch = fresh()
                    ch:take_damage(70)   -- 50 to outer, 20 overflow to inner
                    assert(ch.outer_core == 0, "outer should be 0, got " .. ch.outer_core)
                    assert(ch.inner_core == 30, "inner should be 30, got " .. ch.inner_core)
                    assert(ch.total_damage_pct == 70)
                end,
            },
            {
                name = "applies fully to inner once outer is gone",
                fn = function()
                    local ch = fresh()
                    ch:take_damage(50)   -- exactly drains outer
                    assert(ch.outer_core == 0)
                    ch:take_damage(15)   -- pure inner-core hit
                    assert(ch.inner_core == 35)
                    assert(ch.total_damage_pct == 65)
                end,
            },
            {
                name = "clamps inner_core at 0 (does not go negative)",
                fn = function()
                    local ch = fresh()
                    ch:take_damage(500)
                    assert(ch.outer_core == 0)
                    assert(ch.inner_core == 0)
                    assert(ch:is_dead(), "should be dead after 500 dmg")
                end,
            },
            {
                name = "respects custom maxes",
                fn = function()
                    local ch = fresh({ outer_core_max = 20, inner_core_max = 30 })
                    assert(ch.outer_core == 20)
                    assert(ch.inner_core == 30)
                    ch:take_damage(25)   -- 20 to outer, 5 overflow inner
                    assert(ch.outer_core == 0)
                    assert(ch.inner_core == 25)
                end,
            },
            {
                name = "fractional damage works",
                fn = function(h)
                    local ch = fresh()
                    ch:take_damage(2.5)
                    ch:take_damage(2.5)
                    assert(h.approx(ch.outer_core, 45), "outer ~45, got " .. ch.outer_core)
                    assert(h.approx(ch.total_damage_pct, 5))
                end,
            },
        },
    },
    {
        name = "CoreHealth: is_inner_core_exposed",
        tests = {
            {
                name = "false when outer core remains",
                fn = function()
                    local ch = fresh()
                    assert(ch:is_inner_core_exposed() == false)
                    ch:take_damage(49.9)
                    assert(ch:is_inner_core_exposed() == false)
                end,
            },
            {
                name = "true when outer core hits zero",
                fn = function()
                    local ch = fresh()
                    ch:take_damage(50)
                    assert(ch:is_inner_core_exposed() == true)
                end,
            },
            {
                name = "true after overflow",
                fn = function()
                    local ch = fresh()
                    ch:take_damage(70)
                    assert(ch:is_inner_core_exposed() == true)
                end,
            },
        },
    },
    {
        name = "CoreHealth: get_knockback_multiplier",
        tests = {
            {
                name = "1.0 with outer core intact",
                fn = function()
                    local ch = fresh()
                    assert(ch:get_knockback_multiplier() == 1.0)
                    ch:take_damage(25)
                    assert(ch:get_knockback_multiplier() == 1.0)
                end,
            },
            {
                name = "1.5 once outer core is gone",
                fn = function()
                    local ch = fresh()
                    ch:take_damage(50)
                    assert(ch:get_knockback_multiplier() == 1.5)
                end,
            },
            {
                name = "1.5 also once overflowing into inner",
                fn = function()
                    local ch = fresh()
                    ch:take_damage(80)
                    assert(ch:get_knockback_multiplier() == 1.5)
                end,
            },
        },
    },
    {
        name = "CoreHealth: is_dead",
        tests = {
            {
                name = "false at full health",
                fn = function()
                    assert(fresh():is_dead() == false)
                end,
            },
            {
                name = "false with outer broken but inner alive",
                fn = function()
                    local ch = fresh()
                    ch:take_damage(50)
                    assert(ch:is_dead() == false)
                end,
            },
            {
                name = "true once inner is drained",
                fn = function()
                    local ch = fresh()
                    ch:take_damage(100)
                    assert(ch:is_dead() == true)
                end,
            },
        },
    },
    {
        name = "CoreHealth: reset",
        tests = {
            {
                name = "restores outer, inner, and total_damage_pct",
                fn = function()
                    local ch = fresh()
                    ch:take_damage(80)
                    assert(ch.outer_core == 0 and ch.inner_core == 20)
                    ch:reset()
                    assert(ch.outer_core == 50, "outer reset to 50")
                    assert(ch.inner_core == 50, "inner reset to 50")
                    assert(ch.total_damage_pct == 0, "pct reset")
                    assert(ch:is_inner_core_exposed() == false)
                    assert(ch:is_dead() == false)
                end,
            },
            {
                name = "respects custom maxes set at construction",
                fn = function()
                    local ch = fresh({ outer_core_max = 10, inner_core_max = 5 })
                    ch:take_damage(20)
                    ch:reset()
                    assert(ch.outer_core == 10, "custom outer max preserved")
                    assert(ch.inner_core == 5, "custom inner max preserved")
                end,
            },
        },
    },
}
