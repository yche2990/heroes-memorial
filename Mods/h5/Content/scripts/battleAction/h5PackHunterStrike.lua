local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Pack Hunter (Heroes V wolves, real attacks):
--- After a stack with Pack Hunter makes a melee attack, every other own Pack Hunter stack adjacent to the target attacks it once, in id order:
--- with attack animation and the usual melee rules (first strike, double attack and so on); the target retaliates as usual (not when out of retaliations).
--- The stacks that join in do not move, do not use up their action and do not trigger other wolves (only the attacking stack triggers).
--- No trigger when attacking allies under Berserk or Hypnotize; no joining in if the target is dead or no longer adjacent.

local function hexDistance(a, b)
	local y1, y2 = a:getY(), b:getY()
	local x1 = a:getX() + math.floor(y1 / 2)
	local x2 = b:getX() + math.floor(y2 / 2)
	local dx, dy = x2 - x1, y2 - y1
	if (dx >= 0 and dy >= 0) or (dx < 0 and dy < 0) then
		return math.max(math.abs(dx), math.abs(dy))
	end
	return math.abs(dx) + math.abs(dy)
end

--- Closest pair of hexes of two stacks: returns the distance and the target hex closest to it
local function closest(u, target)
	local hu, ht = u:getHexes(), target:getHexes()
	local best, bestHex = 1000, target:getPosition()
	for i = 1, hu:size() do
		for j = 1, ht:size() do
			local d = hexDistance(hu:at(i), ht:at(j))
			if d < best then best, bestHex = d, ht:at(j) end
		end
	end
	return best, bestHex
end

local function isPackHunter(u)
	local list = u:getBonuses({ type = "BATTLE_EVENT_TRIGGER" })
	for i = 1, list:size() do
		local sub = list:getBonus(i):getSubtype() or ""
		if sub == "h5PackHunter" or sub:sub(-13) == ":h5PackHunter" then return true end
	end
	return false
end

function Script:afterStrike(env, battle, action, strike)
	Base.afterStrike(self, env, battle, action, strike)

	local attacker = action.actor
	if attacker == nil or not attacker:isAlive() or not isPackHunter(attacker) then return end
	if #action.target < 2 then return end
	local target = battle:getUnitByPos(action.target[2].hex, true)
	if target == nil or not target:isAlive() or target:isGhost() or target:isInvincible() then return end
	if not battle:isHostile(attacker, target) then return end

	local pack = battle:getUnitsIf(function(u)
		return u:isAlive() and not u:isGhost() and u:unitID() ~= attacker:unitID()
			and not battle:isHostile(u, attacker) and not battle:isHostile(attacker, u)
			and not u:hasBonuses({ type = "NOT_ACTIVE" }) and isPackHunter(u)
	end)
	table.sort(pack, function(a, b) return a:unitID() < b:unitID() end)

	local targetID = target:unitID()
	for _, w in ipairs(pack) do
		target = battle:getUnitByID(targetID)
		if target == nil or not target:isAlive() then return end
		if w:isAlive() then
			local d, hex = closest(w, target)
			if d == 1 and battle:isMeleeAttackPossible(w, target, w:getPosition()) then
				env:meleeAttack(w, target, hex, 0, true)
			end
		end
	end
end

return Script
