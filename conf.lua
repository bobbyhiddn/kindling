-- conf.lua — LÖVE configuration
-- Loaded once at startup before love.load.

function love.conf(t)
    t.identity            = "kindling"
    t.version             = "11.5"
    t.console             = false
    t.accelerometerjoystick = false

    t.window.title        = "Kindling"
    t.window.width        = 1280
    t.window.height       = 720
    t.window.resizable    = false
    t.window.vsync        = 1
    t.window.minwidth     = 1280
    t.window.minheight    = 720

    -- Disable modules we don't use to keep the binary lean.
    t.modules.physics     = false   -- bump.lua handles AABB; no Box2D needed
    t.modules.video       = false
    t.modules.touch       = false

    -- Keep on (defaults), listed for clarity:
    t.modules.audio       = true
    t.modules.event       = true
    t.modules.graphics    = true
    t.modules.image       = true
    t.modules.joystick    = true
    t.modules.keyboard    = true
    t.modules.math        = true
    t.modules.mouse       = true
    t.modules.sound       = true
    t.modules.system      = true
    t.modules.timer       = true
    t.modules.window      = true
end
