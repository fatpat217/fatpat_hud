Config = {}

-- 'qbox'       = reads qbx_core hunger / thirst
-- 'auto'       = uses Qbox, ESX or QBCore if one is running, otherwise the built-in food/water
-- 'standalone' = built-in food/water that drains over time
-- 'esx'        = reads esx_status (hunger / thirst)
-- 'qb'         = reads qb-core hunger / thirst
Config.Framework = 'qbox'

-- false = works out of the box: dark corners are drawn over the square minimap so it looks round.
-- true  = real round minimap. Needs stream/circlemap.ytd (see README.txt).
Config.UseCircleMask = false

-- Where the UI sits. left is in vw, bottom and size in vh (size = map diameter).
-- Line it up in game with:  /hudalign  and  /hudmove <left> <bottom> <size>
Config.Ui = { left = 1.1, bottom = 2.4, size = 25 }

-- Standalone only: percent lost every Config.Decay.interval ms
Config.Decay = { food = 1.0, water = 1.4, interval = 10000 }
Config.StarveDamage = 2 -- health lost per tick when food or water is 0 (standalone only)

-- Test commands for standalone mode: /eat /drink /hurt
Config.DebugCommands = true

-- GTA minimap placement (fractions of the screen)
Config.Minimap = {
    minimap = { -0.0100, -0.030, 0.180, 0.258 },
    mask    = {  0.200,   0.0,   0.065, 0.20  },
    blur    = {  0.000,   0.015, 0.252, 0.338 },
}
