-- tests/kindle_system_spec.lua
local Kindle = require("src.systems.kindle_system")

local function fresh(opts) return Kindle.new(opts) end

return {
    {
        name = "KindleSystem: add",
        tests = {
            {
                name = "increments meter",
                fn = function()
                    local k = fresh()
                    k:add(15)
                    assert(k.kindle == 15, "got " .. k.kindle)
                end,
            },
            {
                name = "caps at kindle_max",
                fn = function()
                    local k = fresh()
                    k:add(150)        -- default max is 100
                    assert(k.kindle == 100)
                    k:add(50)
                    assert(k.kindle == 100, "still capped, got " .. k.kindle)
                end,
            },
            {
                name = "respects custom max",
                fn = function()
                    local k = fresh({ kindle_max = 30 })
                    k:add(50)
                    assert(k.kindle == 30)
                end,
            },
            {
                name = "resets time_since_combat (delays decay)",
                fn = function()
                    local k = fresh({ kindle_decay_delay = 1.0 })
                    k:add(40)
                    k:update(0.5)
                    assert(k.time_since_combat == 0.5)
                    k:add(10)              -- combat → reset clock
                    assert(k.time_since_combat == 0.0)
                    assert(k.kindle == 50)
                end,
            },
        },
    },
    {
        name = "KindleSystem: spend",
        tests = {
            {
                name = "returns true and deducts when affordable",
                fn = function()
                    local k = fresh()
                    k:add(40)
                    local ok = k:spend(20)
                    assert(ok == true)
                    assert(k.kindle == 20)
                end,
            },
            {
                name = "returns false and does not deduct when too poor",
                fn = function()
                    local k = fresh()
                    k:add(10)
                    local ok = k:spend(20)
                    assert(ok == false)
                    assert(k.kindle == 10, "should be untouched, got " .. k.kindle)
                end,
            },
            {
                name = "spends exactly the meter when amount == kindle",
                fn = function()
                    local k = fresh()
                    k:add(25)
                    assert(k:spend(25) == true)
                    assert(k.kindle == 0)
                end,
            },
            {
                name = "can_afford reports without deducting",
                fn = function()
                    local k = fresh()
                    k:add(15)
                    assert(k:can_afford(10) == true)
                    assert(k:can_afford(16) == false)
                    assert(k.kindle == 15, "can_afford must not mutate")
                end,
            },
        },
    },
    {
        name = "KindleSystem: update / decay",
        tests = {
            {
                name = "does NOT decay before kindle_decay_delay elapses",
                fn = function()
                    local k = fresh({ kindle_decay_delay = 3.0, kindle_decay_rate = 2.0 })
                    k:add(50)
                    k:update(2.0)               -- under threshold
                    assert(k.kindle == 50)
                    k:update(0.9)               -- still under (2.9 < 3.0)
                    assert(k.kindle == 50)
                end,
            },
            {
                name = "decays at kindle_decay_rate once delay has elapsed",
                fn = function(h)
                    -- Verbatim implementation: once `time_since_combat > delay`,
                    -- the *entire* dt gets billed at decay_rate (it doesn't try
                    -- to bill only the portion past the threshold). At small
                    -- frame steps (1/60 s) this rounding is invisible; tests
                    -- assert the actual contract.
                    local k = fresh({ kindle_decay_delay = 1.0, kindle_decay_rate = 10.0 })
                    k:add(50)
                    k:update(1.5)               -- threshold crossed → -10*1.5 = -15
                    assert(h.approx(k.kindle, 35), "expected ~35, got " .. k.kindle)
                end,
            },
            {
                name = "applies decay incrementally on subsequent updates",
                fn = function(h)
                    local k = fresh({ kindle_decay_delay = 0.5, kindle_decay_rate = 4.0 })
                    k:add(20)
                    k:update(0.6)   -- crosses threshold → 20 - 4*0.6 = 17.6
                    assert(h.approx(k.kindle, 17.6), "got " .. k.kindle)
                    k:update(1.0)   -- still past threshold → 17.6 - 4*1.0 = 13.6
                    assert(h.approx(k.kindle, 13.6), "got " .. k.kindle)
                end,
            },
            {
                name = "clamps at zero (does not go negative)",
                fn = function()
                    local k = fresh({ kindle_decay_delay = 0.1, kindle_decay_rate = 100.0 })
                    k:add(5)
                    k:update(10.0)
                    assert(k.kindle == 0, "should clamp at 0, got " .. k.kindle)
                end,
            },
            {
                name = "every add() pushes the decay window further out",
                fn = function()
                    local k = fresh({ kindle_decay_delay = 1.0, kindle_decay_rate = 100.0 })
                    k:add(50)
                    k:update(0.9)               -- right under threshold
                    k:add(0)                    -- triggers reset of clock
                    k:update(0.9)               -- still under
                    assert(k.kindle == 50, "combat resets decay clock; got " .. k.kindle)
                end,
            },
        },
    },
    {
        name = "KindleSystem: reset",
        tests = {
            {
                name = "zeroes meter and decay clock",
                fn = function()
                    local k = fresh()
                    k:add(75)
                    k:update(5.0)
                    k:reset()
                    assert(k.kindle == 0)
                    assert(k.time_since_combat == 0)
                end,
            },
        },
    },
}
