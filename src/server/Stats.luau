--!strict
-- Aggregate, anonymous telemetry (no user IDs stored): joins, new players, purchases,
-- and global peak concurrent users (via MemoryStore). Read back through Open Cloud for METRICS.json.
-- Original work, EXP-002.

local DataStoreService = game:GetService("DataStoreService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")

local Stats = {}

local FLUSH = 60
local pending = {
	joins = 0,
	newPlayers = 0,
	merges = 0,
	rebirths = 0,
	passPurchases = 0,
	productPurchases = 0,
	robuxGross = 0,
	sessionSeconds = 0,
	sessionsEnded = 0,
	clientErrors = 0,
	bestTierSum = 0,
	bestTierSamples = 0,
}
local maxBestTier = 0
local tierHistogram: { [string]: number } = {}
local errorSamples: { string } = {}

local store: DataStore? = nil
local ccuMap: MemoryStoreSortedMap? = nil
pcall(function()
	store = DataStoreService:GetDataStore("MeteorMerge_Stats")
	ccuMap = MemoryStoreService:GetSortedMap("MeteorMerge_CCU")
end)

-- Stores up to 5 distinct client error messages (script path + message, no player data).
function Stats.clientError(message: string)
	pending.clientErrors += 1
	local short = string.sub(message, 1, 200)
	if #errorSamples < 5 and not table.find(errorSamples, short) then
		table.insert(errorSamples, short)
	end
end

-- Records the best tier a player reached this run when their session ends (anonymous aggregate).
function Stats.sessionBestTier(tier: number)
	pending.bestTierSum += tier
	pending.bestTierSamples += 1
	maxBestTier = math.max(maxBestTier, tier)
	local key = "t" .. tier
	tierHistogram[key] = (tierHistogram[key] or 0) + 1
end

function Stats.add(field: string, amount: number?)
	if (pending :: any)[field] ~= nil then
		(pending :: any)[field] += amount or 1
	end
end

local function dayKey(): string
	return "day_" .. os.date("!%Y-%m-%d")
end

local function flush(globalCcu: number?)
	local ds = store
	if not ds or game.GameId == 0 then
		return
	end
	local snapshot = table.clone(pending)
	local samples = errorSamples
	errorSamples = {}
	local maxTier = maxBestTier
	local hist = tierHistogram
	maxBestTier = 0
	tierHistogram = {}
	for k in pending do
		(pending :: any)[k] = 0
	end
	for _, key in { "global", dayKey() } do
		local ok, err = pcall(function()
			ds:UpdateAsync(key, function(old)
				local d = if type(old) == "table" then old else {}
				for k, v in snapshot do
					d[k] = (d[k] or 0) + v
				end
				if globalCcu and globalCcu > (d.peakCcu or 0) then
					d.peakCcu = globalCcu
					d.peakCcuAt = os.date("!%Y-%m-%dT%H:%M:%SZ")
				end
				if #samples > 0 then
					d.errorSamples = d.errorSamples or {}
					for _, e in samples do
						if #d.errorSamples < 10 and not table.find(d.errorSamples, e) then
							table.insert(d.errorSamples, e)
						end
					end
				end
				if maxTier > (d.maxBestTier or 0) then
					d.maxBestTier = maxTier
				end
				if next(hist) then
					d.bestTierHistogram = d.bestTierHistogram or {}
					for k, v in hist do
						d.bestTierHistogram[k] = (d.bestTierHistogram[k] or 0) + v
					end
				end
				d.updatedAt = os.date("!%Y-%m-%dT%H:%M:%SZ")
				return d
			end)
		end)
		if not ok then
			warn("[Stats] flush failed", err)
		end
	end
end

local function globalCcu(): number?
	local map = ccuMap
	if not map then
		return nil
	end
	local count = #Players:GetPlayers()
	local okSet = pcall(function()
		map:SetAsync(game.JobId ~= "" and game.JobId or "studio", count, 150)
	end)
	if not okSet then
		return nil
	end
	local ok, items = pcall(function()
		return map:GetRangeAsync(Enum.SortDirection.Ascending, 200)
	end)
	if not ok or type(items) ~= "table" then
		return nil
	end
	local total = 0
	for _, item in items do
		total += tonumber(item.value) or 0
	end
	return total
end

function Stats.start()
	task.spawn(function()
		while true do
			task.wait(FLUSH)
			flush(globalCcu())
		end
	end)
	game:BindToClose(function()
		flush(nil)
	end)
end

return Stats
