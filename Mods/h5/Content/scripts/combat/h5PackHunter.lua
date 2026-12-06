local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Pack Hunter (H5 Wolf)
--- Now done by the melee attack action patch battleAction/h5PackHunterStrike (adjacent pack hunters really attack,
--- with animation; the target retaliates as usual). This script is kept only so the ability bonus has something to point at; it does nothing.

return Script
