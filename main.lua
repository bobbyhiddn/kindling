-- main.lua — LÖVE entry point.
-- Wires the fixed-60Hz logic clock to love.update and renders a placeholder
-- title in love.draw. Real content (fighters, stage, HUD) is wired by later
-- sessions; this is just enough to launch and quit cleanly.

local FrameClock = require("src.systems.frame_clock")

local clock          -- FrameClock instance
local title_font     -- love.graphics.Font for the placeholder text
local window_w, window_h

-- Game-side update; called by FrameClock at fixed LOGIC_DT (1/60).
local function logic_update(_dt)
    -- Foundations only. Future sessions wire fighters/HUD/stage here.
end

function love.load()
    love.graphics.setBackgroundColor(0.07, 0.05, 0.08, 1)
    title_font = love.graphics.newFont(32)
    window_w, window_h = love.graphics.getDimensions()
    clock = FrameClock.new()
end

function love.update(dt)
    clock:step(dt, logic_update)
end

function love.draw()
    love.graphics.setFont(title_font)
    love.graphics.setColor(0.95, 0.6, 0.3, 1)
    local text = "Kindling — LÖVE2D"
    local tw   = title_font:getWidth(text)
    local th   = title_font:getHeight()
    love.graphics.print(text, (window_w - tw) / 2, (window_h - th) / 2)

    love.graphics.setColor(0.4, 0.4, 0.5, 1)
    local hint = "ESC to quit"
    local hint_font = love.graphics.getFont()
    local hw = hint_font:getWidth(hint)
    love.graphics.print(hint, (window_w - hw) / 2, (window_h - th) / 2 + 48)
    love.graphics.setColor(1, 1, 1, 1)
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end
