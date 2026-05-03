#!/usr/bin/env lua5.1
-- tests/run.lua — minimal headless spec runner.
--
-- Runs with plain `lua5.1 tests/run.lua` from the project root. NO LÖVE
-- dependency: every spec it loads must avoid the `love` namespace, which
-- is the same constraint we put on src/systems/* and src/data/*.
--
-- Each spec file is a regular Lua module that returns a list of
-- { name = "describe block", tests = { { name = "it block", fn = function() ... end } } }
-- — a busted-shaped subset. We intentionally do NOT depend on busted so
-- agents don't have to install anything to run tests.

-- Make `require("src.foo")` resolve from the project root, regardless of
-- where `lua tests/run.lua` is invoked from.
local function script_dir()
    local src = debug.getinfo(1, "S").source
    if src:sub(1, 1) == "@" then src = src:sub(2) end
    return src:match("(.*/)") or "./"
end
local root = script_dir() .. "../"
package.path = root .. "?.lua;" .. root .. "?/init.lua;" .. package.path

-- ─────────────────────── spec helpers ───────────────────────

local function approx(a, b, tol)
    tol = tol or 1e-9
    return math.abs(a - b) <= tol
end

local helpers = { approx = approx }

-- ─────────────────────── runner ───────────────────────

local SPECS = {
    "tests.core_health_spec",
    "tests.kindle_system_spec",
    "tests.attack_data_spec",
}

local total_ok, total_fail = 0, 0
local failures = {}

local function run_spec(spec_name)
    local ok, mod = pcall(require, spec_name)
    if not ok then
        print(("\27[31m[load fail]\27[0m %s\n  %s"):format(spec_name, mod))
        total_fail = total_fail + 1
        failures[#failures + 1] = { spec = spec_name, test = "<load>", err = mod }
        return
    end
    if type(mod) ~= "table" then
        print(("\27[31m[bad spec]\27[0m %s did not return a table"):format(spec_name))
        total_fail = total_fail + 1
        return
    end

    local spec_ok, spec_fail = 0, 0
    for _, group in ipairs(mod) do
        for _, test in ipairs(group.tests or {}) do
            local pass, err = pcall(test.fn, helpers)
            if pass then
                spec_ok = spec_ok + 1
                total_ok = total_ok + 1
            else
                spec_fail = spec_fail + 1
                total_fail = total_fail + 1
                failures[#failures + 1] = {
                    spec = spec_name,
                    test = ("%s :: %s"):format(group.name, test.name),
                    err  = tostring(err),
                }
            end
        end
    end
    local color = spec_fail == 0 and "\27[32m" or "\27[31m"
    print(("%s[%d ok / %d fail]\27[0m %s"):format(color, spec_ok, spec_fail, spec_name))
end

for _, spec in ipairs(SPECS) do
    run_spec(spec)
end

print(("\n──────────\n%d passed, %d failed"):format(total_ok, total_fail))
if total_fail > 0 then
    print("\nFailures:")
    for _, f in ipairs(failures) do
        print(("  ✗ %s — %s\n      %s"):format(f.spec, f.test, f.err))
    end
    os.exit(1)
end
