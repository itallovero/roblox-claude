-- Pacing simulation of an active player (greedy). Run: lune run tools/simulate.luau
local Economy = require("../src/shared/Economy")
local BASE_SLOTS, MAX_BOUGHT, MAX_TIER = 12, 12, 35

local function run(rebirths: number, minutes: number)
	local cash, slots, spawnLevel, quality, bought, best = 30, {}, 0, 0, 0, 1
	local spawnClock = 0
	local reached = {}
	local mult = Economy.multiplier(rebirths, 1.8, false, false, 1)
	for t = 1, minutes * 60 do
		local n = BASE_SLOTS + bought
		cash += Economy.boardIncome(slots) * mult
		spawnClock += 1
		local function empty()
			for i = 1, n do
				if slots[i] == nil then return i end
			end
			return nil
		end
		if spawnClock >= Economy.spawnInterval(spawnLevel, false) then
			spawnClock = 0
			local e = empty()
			if e then slots[e] = quality + 1 end
		end
		-- player buys meteors (human-ish: up to 2 per second)
		for _ = 1, 2 do
			local e = empty()
			local c = Economy.buyMeteorCost(quality)
			if e and cash >= c then cash -= c; slots[e] = quality + 1 end
		end
		-- merge all
		local merged = true
		while merged do
			merged = false
			local seen = {}
			for i = 1, n do
				local tier = slots[i]
				if tier and tier < MAX_TIER then
					if seen[tier] then
						slots[seen[tier]] = nil
						slots[i] = tier + 1
						if tier + 1 > best then best = tier + 1 end
						merged = true
						break
					end
					seen[tier] = i
				end
			end
		end
		-- upgrades
		local qc = Economy.qualityUpgradeCost(quality, best, MAX_TIER)
		if qc and cash >= qc then cash -= qc; quality += 1; for i, v in slots do if v < quality + 1 then slots[i] = quality + 1 end end end
		local sc = Economy.spawnUpgradeCost(spawnLevel)
		if sc and cash >= sc then cash -= sc; spawnLevel += 1 end
		local slc = Economy.slotCost(bought, MAX_BOUGHT)
		if slc and cash >= slc then cash -= slc; bought += 1 end
		if not reached[best] then
			reached[best] = t
		end
	end
	local out = {}
	for tier = 2, best do
		if reached[tier] then table.insert(out, string.format("T%d@%.1fm", tier, reached[tier] / 60)) end
	end
	print(string.format("rebirths=%d best=%d q=%d spawnLv=%d slots=%d  %s", rebirths, best, quality, spawnLevel, BASE_SLOTS + bought, table.concat(out, " ")))
end

for _, r in { 0, 1, 3, 6 } do
	run(r, 60)
end
