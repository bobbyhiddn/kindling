-- src/data/attacks.lua
-- Schema for every entry:
--   name        : string  (debug only)
--   startup     : int     (frames before active)
--   active      : int     (frames hitbox is live)
--   recovery    : int     (frames after active, no cancel)
--   damage      : number  (added to opponent's core_damage_pct)
--   kb_base     : number  (constant in KB formula)
--   kb_scaling  : number  (multiplier on damage% in KB formula)
--   kb_angle    : number  (degrees; 0 = right, 90 = up)
--   kindle      : number  (gained on hit)
--   kindle_cost : number  (required to use; 0 for normals)
--   hitbox      : { ox, oy, w, h }  -- offset from character origin
--   tags        : table   -- e.g. { "aerial", "projectile", "iframes" }

local A = {}

-- ───────────────── Grounded ─────────────────
A.jab1 = {
    name="Jab 1", startup=3,  active=2,  recovery=8,
    damage=3,  kb_base=20, kb_scaling=0.4, kb_angle=60,  kindle=2,
    kindle_cost=0, hitbox={ox=30, oy=-10, w=24, h=20},
    tags={"jab"},
}
A.jab2 = {
    name="Jab 2", startup=3,  active=2,  recovery=8,
    damage=3,  kb_base=20, kb_scaling=0.4, kb_angle=70,  kindle=2,
    kindle_cost=0, hitbox={ox=32, oy=-10, w=24, h=20},
    tags={"jab"},
}
A.jab3 = {
    name="Jab 3", startup=4,  active=3,  recovery=15,
    damage=5,  kb_base=40, kb_scaling=0.6, kb_angle=45,  kindle=4,
    kindle_cost=0, hitbox={ox=34, oy=-10, w=28, h=22},
    tags={"jab", "finisher"},
}
A.ftilt = {
    name="F-Tilt", startup=7,  active=4,  recovery=14,
    damage=9,  kb_base=55, kb_scaling=0.8, kb_angle=40,  kindle=6,
    kindle_cost=0, hitbox={ox=40, oy=-12, w=32, h=24},
    tags={"tilt"},
}
A.utilt = {
    name="U-Tilt", startup=6,  active=5,  recovery=12,
    damage=8,  kb_base=50, kb_scaling=0.85, kb_angle=85, kindle=5,
    kindle_cost=0, hitbox={ox=0, oy=-40, w=40, h=28},
    tags={"tilt", "anti-air"},
}
A.dtilt = {
    name="D-Tilt", startup=5,  active=3,  recovery=10,
    damage=7,  kb_base=40, kb_scaling=0.7, kb_angle=30, kindle=5,
    kindle_cost=0, hitbox={ox=30, oy=10, w=30, h=18},
    tags={"tilt"},
}
A.fsmash = {
    name="F-Smash", startup=14, active=3, recovery=22,
    damage=16, kb_base=85, kb_scaling=1.2, kb_angle=45, kindle=12,
    kindle_cost=0, hitbox={ox=44, oy=-10, w=40, h=28},
    tags={"smash"},
}
A.usmash = {
    name="U-Smash", startup=12, active=4, recovery=20,
    damage=15, kb_base=80, kb_scaling=1.15, kb_angle=90, kindle=10,
    kindle_cost=0, hitbox={ox=0, oy=-44, w=44, h=32},
    tags={"smash"},
}
A.dsmash = {
    name="D-Smash", startup=10, active=6, recovery=24,
    damage=13, kb_base=75, kb_scaling=1.0, kb_angle=30, kindle=10,
    kindle_cost=0, hitbox={ox=0, oy=8, w=72, h=22},
    tags={"smash"},
}

-- ───────────────── Aerials ─────────────────
A.nair = {
    name="Nair", startup=5,  active=12, recovery=10,
    damage=8,  kb_base=45, kb_scaling=0.7, kb_angle=50, kindle=5,
    kindle_cost=0, hitbox={ox=0, oy=0, w=44, h=44},
    tags={"aerial"},
}
A.fair = {
    name="Fair", startup=8,  active=3,  recovery=16,
    damage=12, kb_base=60, kb_scaling=0.9, kb_angle=45, kindle=8,
    kindle_cost=0, hitbox={ox=36, oy=-6, w=32, h=26},
    tags={"aerial"},
}
A.bair = {
    name="Bair", startup=6,  active=3,  recovery=14,
    damage=14, kb_base=65, kb_scaling=1.0, kb_angle=135, kindle=9,
    kindle_cost=0, hitbox={ox=-36, oy=-6, w=32, h=26},
    tags={"aerial", "killer"},
}
A.uair = {
    name="Uair", startup=5,  active=4,  recovery=12,
    damage=10, kb_base=50, kb_scaling=0.8, kb_angle=80, kindle=6,
    kindle_cost=0, hitbox={ox=0, oy=-40, w=36, h=26},
    tags={"aerial"},
}
A.dair = {
    name="Dair", startup=12, active=4,  recovery=20,
    damage=14, kb_base=70, kb_scaling=1.0, kb_angle=270, kindle=10,
    kindle_cost=0, hitbox={ox=0, oy=40, w=32, h=28},
    tags={"aerial", "spike"},
}

-- ───────────────── Specials (cost Kindle) ─────────────────
A.neutral_special = {
    name="Ember Shot", startup=10, active=1, recovery=18,
    damage=6, kb_base=30, kb_scaling=0.5, kb_angle=20, kindle=3,
    kindle_cost=15, hitbox={ox=40, oy=-8, w=20, h=16},
    tags={"special", "projectile"},
}
A.side_special = {
    name="Flame Dash", startup=4, active=10, recovery=14,
    damage=10, kb_base=50, kb_scaling=0.7, kb_angle=40, kindle=4,
    kindle_cost=20, hitbox={ox=24, oy=-10, w=60, h=22},
    tags={"special", "iframes"},
}
A.up_special = {
    name="Rising Cinder", startup=6, active=8, recovery=22,
    damage=8, kb_base=40, kb_scaling=0.6, kb_angle=80, kindle=4,
    kindle_cost=25, hitbox={ox=0, oy=-30, w=36, h=60},
    tags={"special", "recovery"},
}
A.down_special = {
    name="Smolder", startup=4, active=6, recovery=20,
    damage=0, kb_base=0, kb_scaling=0, kb_angle=0, kindle=0,
    kindle_cost=10, hitbox={ox=0, oy=0, w=44, h=44},
    tags={"special", "counter"},
}

return A
