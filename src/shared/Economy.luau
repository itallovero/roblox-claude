--!strict
-- Pure economy math. No Roblox services: unit-tested with Lune (tests/).

local Economy = {}

Economy.INCOME_GROWTH = 2.45
Economy.BUY_BASE = 12
Economy.BUY_GROWTH = 2.9
Economy.SPAWN_BASE_INTERVAL = 5
Economy.SPAWN_MIN_INTERVAL = 0.8
Economy.SPAWN_UPGRADE_MAX = 25
Economy.QUALITY_BASE = 600
Economy.QUALITY_GROWTH = 9
Economy.SLOT_BASE = 250
Economy.SLOT_GROWTH = 2.8

function Economy.incomeOfTier(tier: number): number
	if tier < 1 then
		return 0
	end
	return math.ceil(Economy.INCOME_GROWTH ^ (tier - 1))
end

-- Income per second of a whole board (array/dictionary of tiers) before multipliers.
function Economy.boardIncome(slots: { [number]: number }): number
	local total = 0
	for _, tier in slots do
		total += Economy.incomeOfTier(tier)
	end
	return total
end

function Economy.spawnInterval(spawnLevel: number, vip: boolean): number
	local interval = Economy.SPAWN_BASE_INTERVAL * (0.92 ^ spawnLevel)
	if vip then
		interval *= 0.8
	end
	return math.max(Economy.SPAWN_MIN_INTERVAL, interval)
end

function Economy.spawnUpgradeCost(spawnLevel: number): number?
	if spawnLevel >= Economy.SPAWN_UPGRADE_MAX then
		return nil
	end
	return math.floor(60 * 1.8 ^ spawnLevel)
end

-- Quality q means spawned/bought meteors are tier q + 1.
function Economy.qualityUpgradeCost(quality: number, bestTier: number, maxTier: number): number?
	local nextTier = quality + 2
	-- Can only spawn up to three tiers below your best meteor.
	if nextTier > math.max(1, bestTier - 4) or nextTier > maxTier then
		return nil
	end
	return math.floor(Economy.QUALITY_BASE * Economy.QUALITY_GROWTH ^ quality)
end

function Economy.buyMeteorCost(quality: number): number
	return math.floor(Economy.BUY_BASE * Economy.BUY_GROWTH ^ quality)
end

function Economy.slotCost(boughtSlots: number, maxBought: number): number?
	if boughtSlots >= maxBought then
		return nil
	end
	return math.floor(Economy.SLOT_BASE * Economy.SLOT_GROWTH ^ boughtSlots)
end

function Economy.rebirthTier(rebirths: number, baseTier: number, step: number): number
	return baseTier + rebirths * step
end

function Economy.multiplier(
	rebirths: number,
	rebirthBonus: number,
	doubleCash: boolean,
	vip: boolean,
	boost: number,
	codexTier: number?,
	codexBonus: number?
): number
	local m = rebirthBonus ^ rebirths
	if codexTier and codexBonus then
		m *= 1 + math.max(0, codexTier - 1) * codexBonus
	end
	if doubleCash then
		m *= 2
	end
	if vip then
		m *= 1.25
	end
	return m * math.max(1, boost)
end

function Economy.offlineEarnings(incomePerSecond: number, seconds: number, cap: number, rate: number): number
	if seconds <= 0 or incomePerSecond <= 0 then
		return 0
	end
	return math.floor(incomePerSecond * math.min(seconds, cap) * rate)
end

-- Daily streak reward: grows each consecutive day, resets after 7.
function Economy.dailyReward(streakDay: number, incomePerSecond: number): number
	local day = ((streakDay - 1) % 7) + 1
	return math.floor(math.max(100, incomePerSecond * 60) * day)
end

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

function Economy.format(n: number): string
	if n ~= n then
		return "0"
	end
	local negative = n < 0
	n = math.abs(n)
	local i = 1
	while n >= 1000 and i < #SUFFIXES do
		n /= 1000
		i += 1
	end
	local s
	if i == 1 then
		s = tostring(math.floor(n))
	elseif n >= 100 then
		s = string.format("%d%s", math.floor(n), SUFFIXES[i])
	elseif n >= 10 then
		s = string.format("%.1f%s", math.floor(n * 10) / 10, SUFFIXES[i])
	else
		s = string.format("%.2f%s", math.floor(n * 100) / 100, SUFFIXES[i])
	end
	return (if negative then "-" else "") .. s
end

return Economy
