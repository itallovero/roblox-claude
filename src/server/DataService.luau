--!strict
-- Player persistence with retries and a light session lock. Original work, EXP-002.

local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

local DataService = {}

export type Profile = {
	cash: number,
	slots: { [string]: number }, -- slot index (string key for DataStore) -> tier
	spawnLevel: number,
	quality: number,
	boughtSlots: number,
	rebirths: number,
	bestTier: number,
	bestTierEver: number,
	totalMerges: number,
	totalEarned: number,
	lastOnline: number,
	streak: number,
	lastDailyDay: number,
	boostUntil: number,
	receipts: { string },
	firstJoin: number,
	sessions: number,
	tutorialDone: boolean,
}

local function defaultProfile(): Profile
	return {
		cash = 30,
		slots = {},
		spawnLevel = 0,
		quality = 0,
		boughtSlots = 0,
		rebirths = 0,
		bestTier = 1,
		bestTierEver = 1,
		totalMerges = 0,
		totalEarned = 0,
		lastOnline = 0,
		streak = 0,
		lastDailyDay = 0,
		boostUntil = 0,
		receipts = {},
		firstJoin = os.time(),
		sessions = 0,
		tutorialDone = false,
	}
end

local store: DataStore? = nil
local storeOk = pcall(function()
	store = DataStoreService:GetDataStore("MeteorMerge_" .. Config.DATA_VERSION)
end)

local LOCK_TIMEOUT = 150
local profiles: { [Player]: Profile } = {}
local loaded: { [Player]: boolean } = {}

local function key(player: Player): string
	return "u_" .. player.UserId
end

local function reconcile(data: any): Profile
	local base = defaultProfile()
	if type(data) ~= "table" then
		return base
	end
	for k, v in base :: any do
		if data[k] == nil or typeof(data[k]) ~= typeof(v) then
			data[k] = v
		end
	end
	return data :: Profile
end

-- Returns profile or nil (player should be kicked to avoid overwriting data).
function DataService.load(player: Player): Profile?
	if not storeOk or store == nil or (RunService:IsStudio() and game.GameId == 0) then
		local p = defaultProfile()
		profiles[player] = p
		loaded[player] = true
		return p
	end
	local ds = store :: DataStore
	for attempt = 1, 6 do
		local result: any = nil
		local ok, err = pcall(function()
			ds:UpdateAsync(key(player), function(old)
				local now = os.time()
				if type(old) == "table" and old.lock and old.lock.job ~= game.JobId and now - (old.lock.t or 0) < LOCK_TIMEOUT then
					result = "locked"
					return nil
				end
				local data = type(old) == "table" and old.data or nil
				result = reconcile(data)
				return { data = result, lock = { job = game.JobId, t = now } }
			end)
		end)
		if ok and type(result) == "table" then
			profiles[player] = result
			loaded[player] = true
			return result
		end
		if not ok then
			warn("[DataService] load failed:", err)
		end
		task.wait(if result == "locked" then 5 else 2)
		if not player.Parent then
			return nil
		end
	end
	return nil
end

function DataService.get(player: Player): Profile?
	return profiles[player]
end

function DataService.save(player: Player, release: boolean?): boolean
	local profile = profiles[player]
	if not profile or not loaded[player] then
		return false
	end
	if not storeOk or store == nil or (RunService:IsStudio() and game.GameId == 0) then
		return true
	end
	local ds = store :: DataStore
	profile.lastOnline = os.time()
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			ds:UpdateAsync(key(player), function(old)
				if type(old) == "table" and old.lock and old.lock.job ~= game.JobId and os.time() - (old.lock.t or 0) < LOCK_TIMEOUT then
					-- Another server owns this session; do not overwrite.
					return nil
				end
				return {
					data = profile,
					lock = if release then nil else { job = game.JobId, t = os.time() },
				}
			end)
		end)
		if ok then
			return true
		end
		warn("[DataService] save failed:", err)
		task.wait(1)
	end
	return false
end

function DataService.release(player: Player)
	DataService.save(player, true)
	profiles[player] = nil
	loaded[player] = nil
end

function DataService.all(): { [Player]: Profile }
	return profiles
end

return DataService
