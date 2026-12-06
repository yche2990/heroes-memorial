local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Heroes IV line of sight: for a shooter with H4_LINE_OF_SIGHT_H4C, if the straight line between shooter and target
--- passes over a blocking obstacle (rocks, trees, force field and so on), damage -val% (default 50).
--- In sieges it does not stack with the wall penalty; shooters with NO_WALL_PENALTY are not affected.
--- The line runs between the position hexes of the two stacks (front hex for two-hex units); the end hexes do not count.

local W = 17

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

local function toCube(hex)
	local u = hex:getX() + math.floor(hex:getY() / 2)
	local v = hex:getY()
	return u - v, -u, v
end

local function roundCube(x, y, z)
	local rx, ry, rz = math.floor(x + 0.5), math.floor(y + 0.5), math.floor(z + 0.5)
	local dx, dy, dz = math.abs(rx - x), math.abs(ry - y), math.abs(rz - z)
	if dx > dy and dx > dz then rx = -ry - rz elseif dy > dz then ry = -rx - rz else rz = -rx - ry end
	return rx, ry, rz
end

local function between(a, b)
	local out = {}
	local n = hexDistance(a, b)
	if n <= 1 then return out end
	local ax, ay, az = toCube(a)
	local bx, by, bz = toCube(b)
	for k = 1, n - 1 do
		local t = k / n
		local rx, ry, rz = roundCube(ax + (bx - ax) * t + 1e-6, ay + (by - ay) * t + 2e-6, az + (bz - az) * t - 3e-6)
		local v = rz
		local col = -ry - math.floor(v / 2)
		out[#out + 1] = col + v * W
	end
	return out
end

function Script:getH4LineOfSightFactor(info)
	if not info.shooting then return 0 end
	if not self:hasBonusOfType(info.attackerBonuses, "H4_LINE_OF_SIGHT_H4C") then return 0 end
	if self:hasBonusOfType(info.attackerBonuses, "NO_WALL_PENALTY") then return 0 end
	local a = info.attackerHex or info.attacker:getPosition()
	local d = info.defenderHex or info.defender:getPosition()
	if a == nil or d == nil then return 0 end
	if info.battle:hasWallPenalty(info.attacker, info.defender, a, d) then return 0 end
	for _, id in ipairs(between(a, d)) do
		local obs = info.battle:getObstaclesOnPos(id, true)
		if obs ~= nil and #obs > 0 then
			local value = info.attacker:getBonusesValue({ type = "H4_LINE_OF_SIGHT_H4C" })
			if value <= 0 then value = 50 end
			return -value / 100
		end
	end
	return 0
end

Script:declareBonus("H4_LINE_OF_SIGHT_H4C")
Script:declareBonus("NO_WALL_PENALTY")
Script:addDamageFactor("getH4LineOfSightFactor")

return Script
