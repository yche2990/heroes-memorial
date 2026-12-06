--- Mobile shooter: shared part, marker names and checks
local M = {}

M.ABILITY = "H7_MOBILE_SHOOTER_H7C"
M.SHOT = "H7_MOBILE_SHOT_H7C"     -- Has shot with Shoot then Move: this turn it can only move (or wait, defend)
M.MOVED = "H7_MOBILE_MOVED_H7C"   -- Has moved with Move then Shoot: this turn it can only shoot (or wait, defend)

function M.has(unit, type)
	return unit:hasBonuses({ type = type })
end

function M.inPhase(unit)
	return M.has(unit, M.SHOT) or M.has(unit, M.MOVED)
end

--- Marker: value 1 until the end of the round; removed by the battle event script combat/h7MobilePhase after the remaining step
--- (it can not be removed 'when the stack's turn comes': after an action that does not end the turn the engine activates the stack again and would remove it)
function M.mark(env, unit, type)
	env:updateUnitBonuses(unit, { { type = type, val = 1, duration = "N_TURNS", turns = 1, sourceType = "OTHER", stacking = "h7MobilePhase" } })
end

return M
