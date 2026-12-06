local Script = setmetatable({}, {__index = Base})
Script.__index = Script
--- Mobile shooter: no melee attack in the middle step of Shoot then Move / Move then Shoot
function Script:isAvailable(battle, unit, option)
	if unit:hasBonuses({ type = "H7_MOBILE_SHOT_H7C" }) or unit:hasBonuses({ type = "H7_MOBILE_MOVED_H7C" }) then return false end
	return Base.isAvailable(self, battle, unit, option)
end
function Script:validate(battle, action, problem)
	if action.actor:hasBonuses({ type = "H7_MOBILE_SHOT_H7C" }) or action.actor:hasBonuses({ type = "H7_MOBILE_MOVED_H7C" }) then
		self:addProblem(problem, "core.bonus.H7_MOBILE_SHOOTER_H7C.description.2")
		return false
	end
	return Base.validate(self, battle, action, problem)
end
return Script
