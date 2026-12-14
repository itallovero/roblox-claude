--!strict
-- Meteor Merge: authoritative game server. Original work, EXP-002.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local AnalyticsService = game:GetService("AnalyticsService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)
local DataService = require(script.Parent.DataService)
local World = require(script.Parent.World)
local Visuals = require(script.Parent.MeteorVisuals)

require(script.Parent.ModelLibrary).preload()
World.build()
local Leaderboard = require(script.Parent.Leaderboard)
Leaderboard.start()
local Stats = require(script.Parent.Stats)
Stats.start()

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local ActionRemote = Instance.new("RemoteEvent")
ActionRemote.Name = "Action"
ActionRemote.Parent = remotes
local StateRemote = Instance.new("RemoteEvent")
StateRemote.Name = "State"
StateRemote.Parent = remotes
local ErrorRemote = Instance.new("RemoteEvent")
ErrorRemote.Name = "ClientError"
ErrorRemote.Parent = remotes
local errorBudget: { [Player]: number } = {}
local NotifyRemote = Instance.new("RemoteEvent")
NotifyRemote.Name = "Notify"
NotifyRemote.Parent = remotes
remotes.Parent = ReplicatedStorage

type Quest = { kind: string, target: number, progress: number, text: string, reward: number }

type Session = {
	player: Player,
	profile: DataService.Profile,
	plot: World.Plot,
	parts: { [number]: Model },
	trophy: Model?,
	selected: number?,
	spawnClock: number,
	autoClock: number,
	passes: { [string]: boolean },
	lastMergeAll: number,
	actionBudget: number,
	dirty: boolean,
	cashStat: StringValue,
	rebirthStat: IntValue,
	bestStat: IntValue,
	connections: { RBXScriptConnection },
	joinedAt: number,
	giftsClaimed: number,
	quests: { Quest },
}

local sessions: { [Player]: Session } = {}
local onMeteorClicked: (Session, number) -> ()
local stormUntil = 0

----------------------------------------------------------------------
-- helpers
----------------------------------------------------------------------

local function notify(player: Player, text: string, kind: string?)
	NotifyRemote:FireClient(player, text, kind or "info")
end

local function logFunnel(player: Player, step: number, name: string)
	pcall(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, step, name)
	end)
end

local function logEconomy(player: Player, source: boolean, amount: number, balance: number, transactionType: string, sku: string?)
	pcall(function()
		AnalyticsService:LogEconomyEvent(
			player,
			if source then Enum.AnalyticsEconomyFlowType.Source else Enum.AnalyticsEconomyFlowType.Sink,
			"Cash",
			math.clamp(amount, 0, 1e15),
			math.clamp(balance, 0, 1e15),
			(Enum.AnalyticsEconomyTransactionType :: any)[transactionType].Name,
			sku
		)
	end)
end

local function slotCount(s: Session): number
	local n = Config.BASE_SLOTS + s.profile.boughtSlots
	if s.passes.ExtraSlots then
		n += Config.PASS_EXTRA_SLOTS
	end
	return n
end

local function boostMult(s: Session): number
	if s.profile.boostUntil > os.time() then
		return Config.Products.Boost.mult
	end
	return 1
end

local function multiplier(s: Session, includeBoost: boolean): number
	return Economy.multiplier(
		s.profile.rebirths,
		Config.REBIRTH_BONUS,
		s.passes.DoubleCash == true,
		s.passes.VIP == true,
		if includeBoost then boostMult(s) else 1,
		s.profile.bestTierEver,
		Config.CODEX_BONUS
	)
end

local function rawIncome(s: Session): number
	return Economy.boardIncome(s.profile.slots :: any)
end

local function incomePerSecond(s: Session): number
	return rawIncome(s) * multiplier(s, true)
end

local function slotTier(s: Session, i: number): number?
	return s.profile.slots[tostring(i)]
end

local questEvent: (Session, string, number) -> ()

local function newQuest(s: Session): Quest
	local roll = math.random(1, 5)
	local diff = math.random(1, 3)
	local q: Quest
	if roll == 1 then
		local n = ({ 10, 25, 50 })[diff]
		q = { kind = "merge", target = n, progress = 0, text = "Merge " .. n .. " times", reward = 0 }
	elseif roll == 2 then
		local n = ({ 5, 12, 25 })[diff]
		q = { kind = "buy", target = n, progress = 0, text = "Buy " .. n .. " meteors", reward = 0 }
	elseif roll == 3 then
		local t = math.min(Config.MAX_TIER, s.profile.bestTier + 1)
		q = { kind = "tier", target = t, progress = 0, text = "Create a " .. Config.TIERS[t].name, reward = 0 }
		diff = 3
	elseif roll == 4 then
		local n = ({ 1, 2, 3 })[diff]
		q = { kind = "upgrade", target = n, progress = 0, text = "Buy " .. n .. " upgrade" .. (if n > 1 then "s" else ""), reward = 0 }
	else
		local m = ({ 2, 4, 6 })[diff]
		q = { kind = "play", target = m * 60, progress = 0, text = "Play for " .. m .. " minutes", reward = 0 }
	end
	q.reward = diff
	return q
end

local function fillQuests(s: Session)
	while #s.quests < 3 do
		table.insert(s.quests, newQuest(s))
	end
end

questEvent = function(s: Session, kind: string, amount: number)
	for _, q in s.quests do
		if q.kind == kind and q.progress < q.target then
			if kind == "tier" then
				if amount >= q.target then
					q.progress = q.target
				end
			else
				q.progress = math.min(q.target, q.progress + amount)
			end
		end
	end
end

local function updateTrophy(s: Session)
	if s.trophy then
		s.trophy:Destroy()
		s.trophy = nil
	end
	local tier = s.profile.bestTierEver
	local plot = s.plot
	local maxSlots = Config.BASE_SLOTS + Config.MAX_BOUGHT_SLOTS + Config.PASS_EXTRA_SLOTS
	local depth = math.ceil(maxSlots / Config.SLOT_COLUMNS) * Config.SLOT_SPACING + 6
	local m = Visuals.build(tier, plot.origin * CFrame.new(0, 22, -depth / 2 - 1), 2.4)
	m.Name = "Trophy"
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(260, 50)
	bb.StudsOffset = Vector3.new(0, Visuals.size(tier) * 1.4 + 2, 0)
	bb.MaxDistance = 250
	bb.LightInfluence = 0
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = Config.TIERS[tier].color
	l.TextStrokeTransparency = 0
	l.Text = s.player.DisplayName .. "'s " .. Config.TIERS[tier].name
	l.Parent = bb
	bb.Adornee = m.PrimaryPart
	bb.Parent = m
	CollectionService:AddTag(m, "Trophy")
	m.Parent = workspace.Meteors
	s.trophy = m
end

local function updateTitle(s: Session)
	local head = s.player.Character and s.player.Character:FindFirstChild("Head")
	if not head then
		return
	end
	local old = head:FindFirstChild("CosmicTitle")
	if old then
		old:Destroy()
	end
	local tier = s.profile.bestTierEver
	local bb = Instance.new("BillboardGui")
	bb.Name = "CosmicTitle"
	bb.Size = UDim2.fromOffset(200, 28)
	bb.StudsOffset = Vector3.new(0, if s.passes.VIP then 4 else 2.8, 0)
	bb.MaxDistance = 80
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextStrokeTransparency = 0
	l.TextColor3 = Config.TIERS[tier].color
	l.Text = "✦ " .. Config.TIERS[tier].name .. " Owner"
	l.Parent = bb
	bb.Parent = head
end

local function setSlot(s: Session, i: number, tier: number?)
	s.profile.slots[tostring(i)] = tier
	local old = s.parts[i]
	if old then
		old:Destroy()
		s.parts[i] = nil
	end
	if tier then
		local p = Visuals.create(tier, s.plot.slotPositions[i], workspace.Meteors, true)
		p:SetAttribute("Owner", s.player.UserId)
		p:SetAttribute("Slot", i)
		s.parts[i] = p
		local cd = p:FindFirstChildOfClass("ClickDetector")
		if cd then
			cd.MouseClick:Connect(function(clicker)
				local cs = sessions[clicker]
				if cs == s then
					onMeteorClicked(s, i)
				end
			end)
		end
		if tier > s.profile.bestTier then
			s.profile.bestTier = tier
			s.bestStat.Value = tier
			if tier > s.profile.bestTierEver then
				s.profile.bestTierEver = tier
				updateTrophy(s)
				updateTitle(s)
				if tier >= 8 then
					for _, other in sessions do
						if other ~= s then
							notify(other.player, s.player.DisplayName .. " discovered " .. Config.TIERS[tier].name .. "!", "info")
						end
					end
				end
				if tier >= 5 then
					notify(s.player, "NEW DISCOVERY: " .. Config.TIERS[tier].name .. "! Codex bonus +" .. math.floor(Config.CODEX_BONUS * 100) .. "% income", "discovery")
				end
			end
		end
	end
	s.dirty = true
end

local function emptySlots(s: Session): { number }
	local list = {}
	for i = 1, slotCount(s) do
		if slotTier(s, i) == nil then
			table.insert(list, i)
		end
	end
	return list
end

local function refreshPads(s: Session)
	local n = slotCount(s)
	for i, pad in s.plot.slotPads do
		if i <= n then
			pad.Transparency = 0.35
			pad.Color = Color3.fromRGB(120, 90, 220)
		else
			pad.Transparency = 0.85
			pad.Color = Color3.fromRGB(40, 35, 60)
		end
	end
end

local function addCash(s: Session, amount: number)
	s.profile.cash += amount
	s.profile.totalEarned += amount
	s.dirty = true
end

local function spawnMeteor(s: Session, tier: number): boolean
	local empty = emptySlots(s)
	if #empty == 0 then
		return false
	end
	local i = empty[math.random(1, #empty)]
	setSlot(s, i, math.clamp(tier, 1, Config.MAX_TIER))
	return true
end

local function merge(s: Session, from: number, to: number): boolean
	local a, b = slotTier(s, from), slotTier(s, to)
	if from == to or a == nil or b == nil or a ~= b or a >= Config.MAX_TIER then
		return false
	end
	local pos = s.plot.slotPositions[to]
	setSlot(s, from, nil)
	setSlot(s, to, a + 1)
	Visuals.burst(pos + Vector3.new(0, 2, 0), Config.TIERS[a + 1].color, a + 1 >= 8)
	s.profile.totalMerges += 1
	Stats.add("merges")
	questEvent(s, "merge", 1)
	questEvent(s, "tier", a + 1)
	if s.profile.totalMerges == 1 then
		logFunnel(s.player, 3, "First merge")
	elseif s.profile.totalMerges == 25 then
		logFunnel(s.player, 5, "25 merges")
	end
	if not s.profile.tutorialDone then
		s.profile.tutorialDone = true
	end
	return true
end

-- Merge the lowest-tier pair available. Returns true if a merge happened.
local function mergeLowestPair(s: Session): boolean
	local byTier: { [number]: number } = {}
	local best: { number }? = nil
	local bestTier = math.huge
	for i = 1, slotCount(s) do
		local t = slotTier(s, i)
		if t and t < Config.MAX_TIER then
			local prev = byTier[t]
			if prev then
				if t < bestTier then
					bestTier = t
					best = { prev, i }
				end
				byTier[t] = nil
			else
				byTier[t] = i
			end
		end
	end
	if best then
		return merge(s, best[2], best[1])
	end
	return false
end

onMeteorClicked = function(s: Session, i: number)
	local tier = slotTier(s, i)
	if tier == nil then
		return
	end
	local sel = s.selected
	if sel == nil or slotTier(s, sel) == nil then
		s.selected = i
		Visuals.setSelected(s.parts[i], true)
		return
	end
	if sel == i then
		s.selected = nil
		Visuals.setSelected(s.parts[i], false)
		return
	end
	if slotTier(s, sel) == tier and tier < Config.MAX_TIER then
		s.selected = nil
		merge(s, sel, i)
	else
		local oldPart = s.parts[sel]
		if oldPart then
			Visuals.setSelected(oldPart, false)
		end
		s.selected = i
		Visuals.setSelected(s.parts[i], true)
	end
end

----------------------------------------------------------------------
-- state replication
----------------------------------------------------------------------

local function pushState(s: Session)
	local p = s.profile
	local day = math.floor(os.time() / 86400)
	local rebirthTier = math.min(Config.MAX_TIER, Economy.rebirthTier(p.rebirths, Config.REBIRTH_BASE_TIER, Config.REBIRTH_TIER_STEP))
	StateRemote:FireClient(s.player, {
		cash = p.cash,
		income = incomePerSecond(s),
		mult = multiplier(s, true),
		spawnLevel = p.spawnLevel,
		spawnInterval = Economy.spawnInterval(p.spawnLevel, s.passes.VIP == true),
		spawnCost = Economy.spawnUpgradeCost(p.spawnLevel),
		quality = p.quality,
		spawnTier = p.quality + 1,
		codex = p.bestTierEver,
		codexBonus = (p.bestTierEver - 1) * Config.CODEX_BONUS,
		stormLeft = math.max(0, math.ceil(stormUntil - os.clock())),
		qualityCost = Economy.qualityUpgradeCost(p.quality, p.bestTier, Config.MAX_TIER),
		buyCost = Economy.buyMeteorCost(p.quality),
		slotCost = Economy.slotCost(p.boughtSlots, Config.MAX_BOUGHT_SLOTS),
		slots = slotCount(s),
		filled = slotCount(s) - #emptySlots(s),
		rebirths = p.rebirths,
		rebirthTier = rebirthTier,
		canRebirth = p.bestTier >= rebirthTier,
		bestTier = p.bestTier,
		bestTierEver = p.bestTierEver,
		boostLeft = math.max(0, p.boostUntil - os.time()),
		passes = s.passes,
		dailyReady = p.lastDailyDay ~= day,
		streak = p.streak,
		merges = p.totalMerges,
		tutorialDone = p.tutorialDone,
		quests = (function()
			local list = {}
			for _, q in s.quests do
				table.insert(list, { text = q.text, progress = q.progress, target = q.target, done = q.progress >= q.target, kind = q.kind })
			end
			return list
		end)(),
		giftIndex = s.giftsClaimed + 1,
		giftTotal = #Config.PLAYTIME_GIFTS,
		giftWait = if Config.PLAYTIME_GIFTS[s.giftsClaimed + 1]
			then math.max(0, math.ceil(Config.PLAYTIME_GIFTS[s.giftsClaimed + 1] * 60 - (os.clock() - s.joinedAt)))
			else nil,
	})
	s.cashStat.Value = Economy.format(p.cash)
end

----------------------------------------------------------------------
-- actions (client requests; everything validated here)
----------------------------------------------------------------------

local function spend(s: Session, cost: number?, sku: string): boolean
	if cost == nil then
		return false
	end
	if s.profile.cash < cost then
		notify(s.player, "Not enough cash!", "error")
		return false
	end
	s.profile.cash -= cost
	logEconomy(s.player, false, cost, s.profile.cash, "Shop", sku)
	s.dirty = true
	return true
end

local Actions: { [string]: (Session, any?) -> () } = {}

function Actions.claimQuest(s: Session, arg: any)
	local i = tonumber(arg)
	local q = i and s.quests[i]
	if not q or q.progress < q.target then
		return
	end
	local reward = math.floor(math.max(150 * q.reward, incomePerSecond(s) * 40 * q.reward))
	table.remove(s.quests, i :: number)
	fillQuests(s)
	addCash(s, reward)
	logEconomy(s.player, true, reward, s.profile.cash, "Gameplay", "Quest")
	notify(s.player, "Mission complete! +" .. Economy.format(reward) .. " cash", "reward")
end

function Actions.buy(s: Session)
	if #emptySlots(s) == 0 then
		notify(s.player, "Board full! Merge meteors first.", "error")
		return
	end
	if spend(s, Economy.buyMeteorCost(s.profile.quality), "BuyMeteor") then
		spawnMeteor(s, s.profile.quality + 1)
		questEvent(s, "buy", 1)
	end
end

function Actions.upSpawn(s: Session)
	if spend(s, Economy.spawnUpgradeCost(s.profile.spawnLevel), "SpawnSpeed") then
		s.profile.spawnLevel += 1
		questEvent(s, "upgrade", 1)
	end
end

function Actions.upQuality(s: Session)
	local cost = Economy.qualityUpgradeCost(s.profile.quality, s.profile.bestTier, Config.MAX_TIER)
	if cost == nil then
		notify(s.player, "Merge a higher meteor to unlock!", "error")
		return
	end
	if spend(s, cost, "MeteorQuality") then
		s.profile.quality += 1
		questEvent(s, "upgrade", 1)
		-- Upgrade any meteors below the new spawn tier so the board isn't wasted.
		for i = 1, slotCount(s) do
			local t = slotTier(s, i)
			if t and t < s.profile.quality + 1 then
				setSlot(s, i, s.profile.quality + 1)
			end
		end
	end
end

function Actions.buySlot(s: Session)
	if spend(s, Economy.slotCost(s.profile.boughtSlots, Config.MAX_BOUGHT_SLOTS), "Slot") then
		s.profile.boughtSlots += 1
		questEvent(s, "upgrade", 1)
		refreshPads(s)
	end
end

function Actions.mergeAll(s: Session)
	local now = os.clock()
	if now - s.lastMergeAll < 1 then
		return
	end
	s.lastMergeAll = now
	s.selected = nil
	local count = 0
	task.spawn(function()
		while count < 40 and mergeLowestPair(s) do
			count += 1
			task.wait(0.06)
		end
		if count == 0 then
			notify(s.player, "No pairs to merge.", "info")
		end
	end)
end

function Actions.rebirth(s: Session)
	local p = s.profile
	local need = math.min(Config.MAX_TIER, Economy.rebirthTier(p.rebirths, Config.REBIRTH_BASE_TIER, Config.REBIRTH_TIER_STEP))
	if p.bestTier < need then
		notify(s.player, "Reach " .. Config.TIERS[need].name .. " (tier " .. need .. ") to rebirth.", "error")
		return
	end
	for i in s.parts do
		setSlot(s, i, nil)
	end
	p.slots = {}
	p.cash = 30
	-- spawnLevel, bought slots and Codex are kept (rebirth must feel like a gain, not a loss)
	p.quality = 0
	p.bestTier = 1
	p.rebirths += 1
	Stats.add("rebirths")
	s.rebirthStat.Value = p.rebirths
	s.bestStat.Value = 1
	s.selected = nil
	Visuals.burst(s.plot.origin.Position + Vector3.new(0, 6, 0), Color3.fromRGB(255, 220, 120), true)
	notify(s.player, "REBIRTH! Income x" .. Economy.format(Config.REBIRTH_BONUS ^ p.rebirths) .. " forever. Spawn speed, slots and Codex kept!", "discovery")
	logFunnel(s.player, 6, "First rebirth")
	s.dirty = true
end

function Actions.claimGift(s: Session)
	local minutes = Config.PLAYTIME_GIFTS[s.giftsClaimed + 1]
	if not minutes or os.clock() - s.joinedAt < minutes * 60 then
		return
	end
	s.giftsClaimed += 1
	local idx = s.giftsClaimed
	if idx % 3 == 0 then
		s.profile.boostUntil = math.max(os.time(), s.profile.boostUntil) + 5 * 60
		notify(s.player, "Gift: FREE 3x boost for 5 minutes!", "reward")
	else
		local reward = math.max(200 * idx, incomePerSecond(s) * 45 * idx)
		addCash(s, reward)
		logEconomy(s.player, true, reward, s.profile.cash, "TimedReward", "PlaytimeGift" .. idx)
		notify(s.player, "Gift: +" .. Economy.format(reward) .. " cash!", "reward")
	end
	logFunnel(s.player, 10 + idx, "Playtime gift " .. idx)
end

function Actions.claimDaily(s: Session)
	local p = s.profile
	local day = math.floor(os.time() / 86400)
	if p.lastDailyDay == day then
		return
	end
	if p.lastDailyDay == day - 1 then
		p.streak += 1
	else
		p.streak = 1
	end
	p.lastDailyDay = day
	local reward = Economy.dailyReward(p.streak, incomePerSecond(s))
	addCash(s, reward)
	logEconomy(s.player, true, reward, p.cash, "Onboarding", "Daily")
	notify(s.player, string.format("Day %d reward: +%s cash!", p.streak, Economy.format(reward)), "reward")
end

ErrorRemote.OnServerEvent:Connect(function(player, message)
	if type(message) ~= "string" then
		return
	end
	local n = (errorBudget[player] or 0) + 1
	errorBudget[player] = n
	if n <= 5 then
		Stats.clientError(message)
	end
end)

ActionRemote.OnServerEvent:Connect(function(player, action, arg)
	local s = sessions[player]
	if not s or type(action) ~= "string" then
		return
	end
	if s.actionBudget <= 0 then
		return
	end
	s.actionBudget -= 1
	local fn = Actions[action]
	if fn then
		fn(s, arg)
		pushState(s)
	end
end)

----------------------------------------------------------------------
-- monetization
----------------------------------------------------------------------

local function refreshPasses(s: Session)
	for key, pass in Config.GamePasses do
		if pass.id ~= 0 and not s.passes[key] then
			local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, s.player.UserId, pass.id)
			if ok and owns then
				s.passes[key] = true
			end
		end
	end
	refreshPads(s)
	local head = s.player.Character and s.player.Character:FindFirstChild("Head")
	if s.passes.VIP and head and not head:FindFirstChild("VipTag") then
		local bb = Instance.new("BillboardGui")
		bb.Name = "VipTag"
		bb.Size = UDim2.fromOffset(80, 26)
		bb.StudsOffset = Vector3.new(0, 2.6, 0)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.Text = "★ VIP"
		l.TextColor3 = Color3.fromRGB(255, 215, 60)
		l.TextStrokeTransparency = 0
		l.Font = Enum.Font.FredokaOne
		l.TextScaled = true
		l.Parent = bb
		bb.Parent = head
	end
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	local s = sessions[player]
	if not s or not purchased then
		return
	end
	for key, pass in Config.GamePasses do
		if pass.id == passId then
			s.passes[key] = true
			Stats.add("passPurchases")
			Stats.add("robuxGross", pass.price)
			notify(player, "Thank you! " .. pass.name .. " unlocked!", "reward")
		end
	end
	refreshPasses(s)
	pushState(s)
end)

local productById: { [number]: string } = {}
for key, prod in Config.Products do
	if prod.id ~= 0 then
		productById[prod.id] = key
	end
end

local function grantProduct(s: Session, key: string): boolean
	local prod = (Config.Products :: any)[key]
	if not prod then
		return false
	end
	if prod.kind == "cash" then
		local amount = math.max(250 * prod.minutes, incomePerSecond(s) * 60 * prod.minutes)
		addCash(s, amount)
		logEconomy(s.player, true, amount, s.profile.cash, "IAP", key)
		notify(s.player, "+" .. Economy.format(amount) .. " cash!", "reward")
	elseif prod.kind == "boost" then
		s.profile.boostUntil = math.max(os.time(), s.profile.boostUntil) + prod.seconds
		notify(s.player, "3x income boost active!", "reward")
	elseif prod.kind == "shower" then
		local tier = math.min(Config.MAX_TIER, s.profile.quality + 3)
		local leftover = 0
		for _ = 1, prod.count do
			if not spawnMeteor(s, tier) then
				leftover += 1
			end
		end
		if leftover > 0 then
			local amount = Economy.incomeOfTier(tier) * multiplier(s, false) * 120 * leftover
			addCash(s, amount)
		end
		notify(s.player, "Meteor Shower incoming!", "reward")
	elseif prod.kind == "lucky" then
		local tier = math.clamp(s.profile.bestTier, 2, Config.MAX_TIER)
		if not spawnMeteor(s, tier) then
			local amount = Economy.incomeOfTier(tier) * multiplier(s, false) * 600
			addCash(s, amount)
			notify(s.player, "Board full: converted to " .. Economy.format(amount) .. " cash!", "reward")
		else
			notify(s.player, "Lucky " .. Config.TIERS[tier].name .. " landed!", "reward")
		end
	end
	s.dirty = true
	return true
end

MarketplaceService.ProcessReceipt = function(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local s = player and sessions[player]
	if not s then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local rid = tostring(receipt.PurchaseId)
	if table.find(s.profile.receipts, rid) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local key = productById[receipt.ProductId]
	if not key then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if not grantProduct(s, key) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	table.insert(s.profile.receipts, rid)
	Stats.add("productPurchases")
	Stats.add("robuxGross", tonumber(receipt.CurrencySpent) or 0)
	while #s.profile.receipts > 50 do
		table.remove(s.profile.receipts, 1)
	end
	if not DataService.save(player :: Player) then
		-- Roll back is not possible for spawned meteors; keep it granted but let Roblox retry is worse.
		warn("[Receipt] save failed after grant", rid)
	end
	pushState(s)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

----------------------------------------------------------------------
-- player lifecycle
----------------------------------------------------------------------

local function onPlayerAdded(player: Player)
	logFunnel(player, 1, "Joined")
	local profile = DataService.load(player)
	if not profile then
		player:Kick("Could not load your data. Please rejoin in a minute.")
		return
	end
	if not player.Parent then
		DataService.release(player)
		return
	end
	local plot = World.claim(player)
	if not plot then
		player:Kick("Server is full, please join another server.")
		DataService.release(player)
		return
	end

	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local cash = Instance.new("StringValue")
	cash.Name = "Cash"
	cash.Parent = ls
	local best = Instance.new("IntValue")
	best.Name = "Best"
	best.Value = profile.bestTier
	best.Parent = ls
	local reb = Instance.new("IntValue")
	reb.Name = "Rebirths"
	reb.Value = profile.rebirths
	reb.Parent = ls
	ls.Parent = player

	local s: Session = {
		player = player,
		profile = profile,
		plot = plot,
		parts = {},
		trophy = nil,
		selected = nil,
		spawnClock = 0,
		autoClock = 0,
		passes = {},
		lastMergeAll = 0,
		actionBudget = 15,
		dirty = false,
		cashStat = cash,
		rebirthStat = reb,
		bestStat = best,
		connections = {},
		joinedAt = os.clock(),
		giftsClaimed = 0,
		quests = {},
	}
	sessions[player] = s
	profile.sessions += 1

	-- Restore board
	for k, tier in profile.slots do
		local i = tonumber(k)
		if i and type(tier) == "number" then
			setSlot(s, i, tier)
		end
	end
	refreshPasses(s)

	fillQuests(s)
	-- New players start with 4 pebbles so the first merge happens within seconds
	if profile.sessions == 1 and next(profile.slots) == nil then
		for _ = 1, 4 do
			spawnMeteor(s, 1)
		end
	end

	-- Offline earnings
	if profile.lastOnline > 0 then
		local away = os.time() - profile.lastOnline
		local earned = Economy.offlineEarnings(rawIncome(s) * multiplier(s, false), away, Config.OFFLINE_CAP_SECONDS, Config.OFFLINE_RATE)
		if earned > 0 then
			addCash(s, earned)
			task.delay(3, notify, player, "Welcome back! Your meteors earned " .. Economy.format(earned) .. " while you were away.", "reward")
		end
	end

	table.insert(
		s.connections,
		player.CharacterAdded:Connect(function(char)
			task.wait(0.5)
			local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				root.CFrame = plot.origin * CFrame.new(0, 5, 30)
			end
			refreshPasses(s)
			updateTitle(s)
		end)
	)
	if player.Character then
		local root = player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			root.CFrame = plot.origin * CFrame.new(0, 5, 30)
		end
	end
	updateTrophy(s)
	updateTitle(s)

	Stats.add("joins")
	if profile.sessions == 1 then
		Stats.add("newPlayers")
		logFunnel(player, 2, "Data loaded (new)")
	end
	pushState(s)
end

local function onPlayerRemoving(player: Player)
	local s = sessions[player]
	if s then
		task.spawn(Leaderboard.submit, player, s.profile)
		Stats.add("sessionSeconds", math.floor(os.clock() - s.joinedAt))
		Stats.add("sessionsEnded")
		Stats.sessionBestTier(s.profile.bestTier)
		sessions[player] = nil
		for _, c in s.connections do
			c:Disconnect()
		end
		for _, p in s.parts do
			p:Destroy()
		end
		if s.trophy then
			s.trophy:Destroy()
		end
		World.release(s.plot)
		for _, pad in s.plot.slotPads do
			pad.Transparency = 0.6
			pad.Color = Color3.fromRGB(60, 55, 90)
		end
	end
	DataService.release(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, p in Players:GetPlayers() do
	task.spawn(onPlayerAdded, p)
end

game:BindToClose(function()
	local threads = {}
	for player in sessions do
		table.insert(
			threads,
			task.spawn(function()
				DataService.release(player)
			end)
		)
	end
	task.wait(3)
end)

----------------------------------------------------------------------
-- main loops
----------------------------------------------------------------------

-- Income + state push (1 Hz)
task.spawn(function()
	while true do
		task.wait(Config.INCOME_TICK)
		for _, s in sessions do
			questEvent(s, "play", Config.INCOME_TICK)
			local inc = incomePerSecond(s) * Config.INCOME_TICK
			if inc > 0 then
				addCash(s, inc)
			end
			s.actionBudget = 15
			pushState(s)
		end
	end
end)

-- Spawner + auto merge (10 Hz)
task.spawn(function()
	local last = os.clock()
	while true do
		task.wait(0.1)
		local now = os.clock()
		local dt = now - last
		last = now
		for _, s in sessions do
			s.spawnClock += dt
			local interval = Economy.spawnInterval(s.profile.spawnLevel, s.passes.VIP == true)
			if os.clock() < stormUntil then
				interval *= Config.STORM_SPAWN_FACTOR
			end
			if s.spawnClock >= interval then
				s.spawnClock = 0
				spawnMeteor(s, s.profile.quality + 1)
			end
			if s.passes.AutoMerge then
				s.autoClock += dt
				if s.autoClock >= Config.AUTO_MERGE_INTERVAL then
					s.autoClock = 0
					mergeLowestPair(s)
				end
			end
		end
	end
end)

-- Autosave
task.spawn(function()
	while true do
		task.wait(Config.AUTOSAVE_SECONDS)
		for player, s in sessions do
			if s.dirty then
				s.dirty = false
				task.spawn(DataService.save, player)
				task.spawn(Leaderboard.submit, player, s.profile)
			end
		end
	end
end)

-- Global meteor storm: every few minutes all players get much faster spawns for a short time.
task.spawn(function()
	while true do
		task.wait(Config.STORM_EVERY)
		stormUntil = os.clock() + Config.STORM_DURATION
		for _, s in sessions do
			notify(s.player, "☄️ METEOR STORM! Meteors fall 2.5x faster for 60s!", "discovery")
		end
	end
end)

return {
	Actions = Actions,
	sessions = sessions,
	grantProduct = grantProduct,
	merge = merge,
	World = World,
}
