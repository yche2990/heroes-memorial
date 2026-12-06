local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Mobile shooter: turn marker handling.
--- Shoot then Move and Move then Shoot do not end the turn; afterwards they leave a marker (shot / moved, value 1, until the end of the round)
--- that limits the remaining step of this turn. This script advances the marker when an action ends:
---   value 1 (Shoot then Move / Move then Shoot just done) -> value 2 (waiting for the remaining step);
---   value 2 (the remaining step is done too) -> removed, so extra actions from morale are not limited.
--- If Wait is chosen for the remaining step, the marker goes back to value 1 and is removed only after the stack acts again and does that step.

local TYPES = { "H7_MOBILE_SHOT_H7C", "H7_MOBILE_MOVED_H7C" }

local function marker(unit)
	for _, t in ipairs(TYPES) do
		local list = unit:getBonuses({ type = t })
		if list:size() > 0 then return t, list end
	end
	return nil, nil
end

local function setVal(server, battle, unit, t, list, val)
	server:removeUnitBonuses(battle, unit, list)
	server:addUnitBonus(battle, unit, { type = t, val = val, duration = ENUM.BonusDuration.nTurns, turns = 1,
		sourceType = ENUM.BonusSource.other, stacking = "h7MobilePhase", hidden = true }, true)
end

function Script:onWait(server, battle, unit, other, payload)
	if not unit:isAlive() then return end
	local t, list = marker(unit)
	if t ~= nil then setVal(server, battle, unit, t, list, 1) end
end

function Script:onActionFinished(server, battle, unit, other, payload)
	if other == nil or other:unitID() ~= unit:unitID() or not unit:isAlive() then return end
	local t, list = marker(unit)
	if t == nil then return end
	local val = list:totalValue()
	if val <= 1 then
		setVal(server, battle, unit, t, list, val + 1)
	else
		server:removeUnitBonuses(battle, unit, list)
	end
end

return Script
