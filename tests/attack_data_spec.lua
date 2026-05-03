-- tests/attack_data_spec.lua
-- Schema validation for src/data/attacks.lua per redesign doc §4.
--
-- Every attack must have all REQUIRED scalar fields, a well-formed hitbox
-- table, and a tags table. Numeric fields must be numbers. Frame counts
-- must be positive integers. The full set must include the moves the
-- design currently calls out (jab/tilt/smash/aerial/special families) so
-- that someone removing a move accidentally fails the test.

local A = require("src.data.attacks")

local REQUIRED_SCALARS = {
    "name", "startup", "active", "recovery",
    "damage", "kb_base", "kb_scaling", "kb_angle",
    "kindle", "kindle_cost",
}

local NUMERIC_FIELDS = {
    "startup", "active", "recovery",
    "damage", "kb_base", "kb_scaling", "kb_angle",
    "kindle", "kindle_cost",
}

local POSITIVE_INT_FIELDS = { "startup", "active", "recovery" }

local NON_NEGATIVE_FIELDS = {
    "damage", "kb_base", "kb_scaling", "kindle", "kindle_cost",
}

-- Moves the design contract requires; if any disappear, the spec fails.
local REQUIRED_MOVES = {
    "jab1", "jab2", "jab3",
    "ftilt", "utilt", "dtilt",
    "fsmash", "usmash", "dsmash",
    "nair", "fair", "bair", "uair", "dair",
    "neutral_special", "side_special", "up_special", "down_special",
}

local function is_int(n)
    return type(n) == "number" and n == math.floor(n)
end

local function assert_schema(name, atk)
    assert(type(atk) == "table", name .. " is not a table")
    for _, k in ipairs(REQUIRED_SCALARS) do
        assert(atk[k] ~= nil, name .. " missing field: " .. k)
    end
    assert(type(atk.name) == "string", name .. ".name not a string")
    for _, k in ipairs(NUMERIC_FIELDS) do
        assert(type(atk[k]) == "number",
            name .. "." .. k .. " not a number (got " .. type(atk[k]) .. ")")
    end
    for _, k in ipairs(POSITIVE_INT_FIELDS) do
        assert(is_int(atk[k]) and atk[k] >= 1,
            name .. "." .. k .. " must be positive integer (got " .. tostring(atk[k]) .. ")")
    end
    for _, k in ipairs(NON_NEGATIVE_FIELDS) do
        assert(atk[k] >= 0,
            name .. "." .. k .. " must be non-negative (got " .. atk[k] .. ")")
    end
    assert(atk.kb_angle >= -360 and atk.kb_angle <= 360,
        name .. ".kb_angle out of [-360, 360]: " .. atk.kb_angle)

    -- hitbox
    assert(type(atk.hitbox) == "table", name .. ".hitbox missing")
    local hb = atk.hitbox
    for _, k in ipairs({ "ox", "oy", "w", "h" }) do
        assert(type(hb[k]) == "number", name .. ".hitbox." .. k .. " not a number")
    end
    assert(hb.w > 0, name .. ".hitbox.w must be > 0")
    assert(hb.h > 0, name .. ".hitbox.h must be > 0")

    -- tags
    assert(type(atk.tags) == "table", name .. ".tags missing")
    for i, t in ipairs(atk.tags) do
        assert(type(t) == "string",
            name .. ".tags[" .. i .. "] not a string (got " .. type(t) .. ")")
    end
end

-- Build per-move schema tests dynamically so each move shows up in the
-- runner's output and a single failure points to the bad key by name.
local schema_tests = {}
for _, key in ipairs(REQUIRED_MOVES) do
    schema_tests[#schema_tests + 1] = {
        name = "schema valid for " .. key,
        fn = function()
            local atk = A[key]
            assert(atk ~= nil, "missing required move: " .. key)
            assert_schema(key, atk)
        end,
    }
end

-- Fallback: any *additional* keys (designer-added) also pass schema.
schema_tests[#schema_tests + 1] = {
    name = "all entries (including any future extras) pass schema",
    fn = function()
        for name, atk in pairs(A) do
            assert_schema(name, atk)
        end
    end,
}

return {
    {
        name = "attacks.lua: required moves present + schema",
        tests = schema_tests,
    },
    {
        name = "attacks.lua: contract sanity",
        tests = {
            {
                name = "specials carry kindle_cost > 0",
                fn = function()
                    for _, key in ipairs({
                        "neutral_special", "side_special",
                        "up_special", "down_special",
                    }) do
                        local atk = A[key]
                        assert(atk.kindle_cost > 0,
                            key .. " must cost kindle (got " .. atk.kindle_cost .. ")")
                    end
                end,
            },
            {
                name = "normals are free (kindle_cost == 0)",
                fn = function()
                    for _, key in ipairs({
                        "jab1", "jab2", "jab3",
                        "ftilt", "utilt", "dtilt",
                        "fsmash", "usmash", "dsmash",
                        "nair", "fair", "bair", "uair", "dair",
                    }) do
                        local atk = A[key]
                        assert(atk.kindle_cost == 0,
                            key .. " is a normal — kindle_cost must be 0 (got "
                                .. atk.kindle_cost .. ")")
                    end
                end,
            },
            {
                name = "every special carries the 'special' tag",
                fn = function()
                    for _, key in ipairs({
                        "neutral_special", "side_special",
                        "up_special", "down_special",
                    }) do
                        local atk = A[key]
                        local found = false
                        for _, t in ipairs(atk.tags) do
                            if t == "special" then found = true; break end
                        end
                        assert(found, key .. " missing 'special' tag")
                    end
                end,
            },
            {
                name = "every aerial carries the 'aerial' tag",
                fn = function()
                    for _, key in ipairs({ "nair", "fair", "bair", "uair", "dair" }) do
                        local atk = A[key]
                        local found = false
                        for _, t in ipairs(atk.tags) do
                            if t == "aerial" then found = true; break end
                        end
                        assert(found, key .. " missing 'aerial' tag")
                    end
                end,
            },
            {
                name = "dair points downward (spike)",
                fn = function()
                    -- 270° = straight down in math-class CCW; module inverts Y.
                    assert(A.dair.kb_angle == 270,
                        "dair must be a spike (kb_angle=270), got " .. A.dair.kb_angle)
                end,
            },
        },
    },
}
