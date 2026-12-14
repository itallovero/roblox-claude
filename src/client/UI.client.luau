--!strict
-- Meteor Merge: client UI built entirely in code. Original work, EXP-002.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local SocialService = game:GetService("SocialService")
local AvatarEditorService = game:GetService("AvatarEditorService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Economy = require(Shared:WaitForChild("Economy"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Action = Remotes:WaitForChild("Action") :: RemoteEvent
local StateRemote = Remotes:WaitForChild("State") :: RemoteEvent
local NotifyRemote = Remotes:WaitForChild("Notify") :: RemoteEvent

local player = Players.LocalPlayer
local FONT = Enum.Font.FredokaOne

local gui = Instance.new("ScreenGui")
gui.Name = "MeteorMergeUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local scale = Instance.new("UIScale")
scale.Parent = gui
local function rescale()
	local cam = Workspace.CurrentCamera
	if cam then
		local v = cam.ViewportSize
		scale.Scale = math.clamp(math.min(v.X / 1100, v.Y / 650), 0.55, 1.25)
	end
end
rescale()
if Workspace.CurrentCamera then
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
end

local function corner(parent: Instance, r: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 12)
	c.Parent = parent
end

local function stroke(parent: Instance, color: Color3?, thick: number?)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(20, 10, 40)
	s.Thickness = thick or 3
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

local function label(parent: Instance, text: string, size: UDim2, pos: UDim2, color: Color3?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = size
	l.Position = pos
	l.Font = FONT
	l.Text = text
	l.TextScaled = true
	l.TextColor3 = color or Color3.new(1, 1, 1)
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Color = Color3.fromRGB(20, 10, 40)
	s.Parent = l
	l.Parent = parent
	return l
end

local function button(parent: Instance, text: string, color: Color3, size: UDim2, pos: UDim2): TextButton
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = pos
	b.BackgroundColor3 = color
	b.AutoButtonColor = true
	b.Font = FONT
	b.Text = text
	b.TextScaled = true
	b.TextColor3 = Color3.new(1, 1, 1)
	corner(b)
	stroke(b)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 4)
	pad.Parent = b
	local ts = Instance.new("UIStroke")
	ts.Thickness = 2
	ts.Color = Color3.fromRGB(20, 10, 40)
	ts.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	ts.Parent = b
	b.Parent = parent
	b.MouseButton1Down:Connect(function()
		local s = b.Size
		TweenService:Create(b, TweenInfo.new(0.06), { Size = UDim2.new(s.X.Scale, s.X.Offset - 4, s.Y.Scale, s.Y.Offset - 4) }):Play()
		task.delay(0.08, function()
			TweenService:Create(b, TweenInfo.new(0.08), { Size = s }):Play()
		end)
	end)
	return b
end

----------------------------------------------------------------------
-- Top bar: cash
----------------------------------------------------------------------
local top = Instance.new("Frame")
top.Size = UDim2.fromOffset(360, 92)
top.Position = UDim2.new(0.5, -180, 0, 6)
top.BackgroundColor3 = Color3.fromRGB(35, 20, 70)
top.BackgroundTransparency = 0.15
corner(top, 16)
stroke(top, Color3.fromRGB(255, 200, 60), 3)
top.Parent = gui
local cashLabel = label(top, "$0", UDim2.new(1, -16, 0, 52), UDim2.fromOffset(8, 4), Color3.fromRGB(255, 225, 80))
local incomeLabel = label(top, "+0/s", UDim2.new(1, -16, 0, 28), UDim2.fromOffset(8, 58), Color3.fromRGB(170, 255, 170))

local boostLabel = label(gui, "", UDim2.fromOffset(420, 26), UDim2.new(0.5, -210, 0, 102), Color3.fromRGB(255, 140, 255))

----------------------------------------------------------------------
-- Goal panel: next discovery + codex progress (answers "what am I working toward?")
----------------------------------------------------------------------
local goal = Instance.new("Frame")
goal.Size = UDim2.fromOffset(480, 78)
goal.Position = UDim2.new(0.5, -240, 1, -86)
goal.BackgroundColor3 = Color3.fromRGB(30, 18, 60)
goal.BackgroundTransparency = 0.1
corner(goal, 14)
stroke(goal, Color3.fromRGB(140, 100, 255), 3)
goal.Parent = gui
local swatch = Instance.new("Frame")
swatch.Size = UDim2.fromOffset(46, 46)
swatch.Position = UDim2.fromOffset(10, 8)
swatch.BackgroundColor3 = Color3.new(1, 1, 1)
corner(swatch, 23)
stroke(swatch, Color3.new(1, 1, 1), 2)
swatch.Parent = goal
local goalTitle = label(goal, "", UDim2.new(1, -72, 0, 28), UDim2.fromOffset(64, 4), Color3.fromRGB(255, 230, 120))
goalTitle.TextXAlignment = Enum.TextXAlignment.Left
local goalSub = label(goal, "", UDim2.new(1, -72, 0, 22), UDim2.fromOffset(64, 32), Color3.fromRGB(210, 210, 255))
goalSub.TextXAlignment = Enum.TextXAlignment.Left
local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -20, 0, 12)
barBg.Position = UDim2.new(0, 10, 1, -18)
barBg.BackgroundColor3 = Color3.fromRGB(15, 8, 30)
corner(barBg, 6)
barBg.Parent = goal
local barFill = Instance.new("Frame")
barFill.Size = UDim2.fromScale(0, 1)
barFill.BackgroundColor3 = Color3.fromRGB(120, 255, 160)
corner(barFill, 6)
barFill.Parent = barBg

----------------------------------------------------------------------
-- Right action column
----------------------------------------------------------------------
local col = Instance.new("Frame")
col.BackgroundTransparency = 1
col.Size = UDim2.fromOffset(230, 430)
col.Position = UDim2.new(1, -240, 0.5, -215)
col.Parent = gui
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.Parent = col

local BTN = UDim2.fromOffset(230, 62)
local buyBtn = button(col, "Buy Meteor", Color3.fromRGB(60, 170, 255), BTN, UDim2.new())
local mergeBtn = button(col, "MERGE ALL", Color3.fromRGB(255, 140, 30), BTN, UDim2.new())
local spawnBtn = button(col, "Faster Spawns", Color3.fromRGB(80, 200, 120), BTN, UDim2.new())
local qualityBtn = button(col, "Better Meteors", Color3.fromRGB(170, 90, 255), BTN, UDim2.new())
local slotBtn = button(col, "+1 Slot", Color3.fromRGB(90, 120, 200), BTN, UDim2.new())
local rebirthBtn = button(col, "Rebirth", Color3.fromRGB(230, 60, 110), BTN, UDim2.new())

buyBtn.Activated:Connect(function()
	Action:FireServer("buy")
end)
mergeBtn.Activated:Connect(function()
	Action:FireServer("mergeAll")
end)
spawnBtn.Activated:Connect(function()
	Action:FireServer("upSpawn")
end)
qualityBtn.Activated:Connect(function()
	Action:FireServer("upQuality")
end)
slotBtn.Activated:Connect(function()
	Action:FireServer("buySlot")
end)

----------------------------------------------------------------------
-- Left column: shop + daily
----------------------------------------------------------------------
local left = Instance.new("Frame")
left.BackgroundTransparency = 1
left.Size = UDim2.fromOffset(130, 390)
left.Position = UDim2.new(0, 10, 0.5, -130)
left.Parent = gui
local ll = Instance.new("UIListLayout")
ll.Padding = UDim.new(0, 8)
ll.Parent = left
local shopBtn = button(left, "🛒 SHOP", Color3.fromRGB(255, 190, 40), UDim2.fromOffset(130, 56), UDim2.new())
local dailyBtn = button(left, "🎁 Daily", Color3.fromRGB(70, 200, 200), UDim2.fromOffset(130, 56), UDim2.new())
local boostBtn = button(left, "⚡ 3x Boost", Color3.fromRGB(220, 80, 255), UDim2.fromOffset(130, 56), UDim2.new())

local codexBtn = button(left, "📖 Codex", Color3.fromRGB(140, 90, 255), UDim2.fromOffset(130, 56), UDim2.new())
local giftBtn = button(left, "🎁 Gift", Color3.fromRGB(255, 110, 150), UDim2.fromOffset(130, 56), UDim2.new())
local inviteBtn = button(left, "👋 Invite", Color3.fromRGB(80, 150, 255), UDim2.fromOffset(130, 56), UDim2.new())
giftBtn.Activated:Connect(function()
	Action:FireServer("claimGift")
end)
inviteBtn.Activated:Connect(function()
	local ok, can = pcall(SocialService.CanSendGameInviteAsync, SocialService, player)
	if ok and can then
		pcall(SocialService.PromptGameInvite, SocialService, player)
	end
end)
task.spawn(function()
	local ok, can = pcall(SocialService.CanSendGameInviteAsync, SocialService, player)
	inviteBtn.Visible = ok and can == true
end)

dailyBtn.Activated:Connect(function()
	Action:FireServer("claimDaily")
end)

----------------------------------------------------------------------
-- Codex book: all 35 tiers, locked ones shown as "???"
----------------------------------------------------------------------
local codexFrame = Instance.new("Frame")
codexFrame.Size = UDim2.fromOffset(640, 440)
codexFrame.Position = UDim2.new(0.5, -320, 0.5, -220)
codexFrame.BackgroundColor3 = Color3.fromRGB(25, 15, 50)
codexFrame.Visible = false
corner(codexFrame, 18)
stroke(codexFrame, Color3.fromRGB(140, 100, 255), 4)
codexFrame.Parent = gui
local codexTitle = label(codexFrame, "COSMIC CODEX", UDim2.new(1, -80, 0, 40), UDim2.fromOffset(20, 8), Color3.fromRGB(200, 170, 255))
local codexClose = button(codexFrame, "X", Color3.fromRGB(200, 50, 70), UDim2.fromOffset(44, 44), UDim2.new(1, -54, 0, 8))
codexClose.Activated:Connect(function()
	codexFrame.Visible = false
end)
local codexScroll = Instance.new("ScrollingFrame")
codexScroll.Size = UDim2.new(1, -30, 1, -66)
codexScroll.Position = UDim2.fromOffset(15, 56)
codexScroll.BackgroundTransparency = 1
codexScroll.ScrollBarThickness = 8
codexScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
codexScroll.CanvasSize = UDim2.new()
codexScroll.Parent = codexFrame
local codexGrid = Instance.new("UIGridLayout")
codexGrid.CellSize = UDim2.fromOffset(112, 96)
codexGrid.CellPadding = UDim2.fromOffset(8, 8)
codexGrid.SortOrder = Enum.SortOrder.LayoutOrder
codexGrid.Parent = codexScroll
type CodexCell = { frame: Frame, orb: Frame, name: TextLabel }
local codexCells: { CodexCell } = {}
for t = 1, Config.MAX_TIER do
	local cell = Instance.new("Frame")
	cell.LayoutOrder = t
	cell.BackgroundColor3 = Color3.fromRGB(40, 28, 75)
	corner(cell, 12)
	cell.Parent = codexScroll
	local orb = Instance.new("Frame")
	orb.Size = UDim2.fromOffset(40, 40)
	orb.Position = UDim2.new(0.5, -20, 0, 6)
	corner(orb, 20)
	stroke(orb, Color3.new(1, 1, 1), 2)
	orb.Parent = cell
	local num = label(orb, tostring(t), UDim2.fromScale(1, 1), UDim2.new(), Color3.new(1, 1, 1))
	num.ZIndex = 2
	local name = label(cell, "???", UDim2.new(1, -8, 0, 40), UDim2.fromOffset(4, 50))
	name.TextWrapped = true
	codexCells[t] = { frame = cell, orb = orb, name = name }
end
local function refreshCodex(best: number)
	for t, c in codexCells do
		local info = Config.TIERS[t]
		if t <= best then
			c.orb.BackgroundColor3 = info.color
			c.name.Text = info.name .. "\n+" .. Economy.format(Economy.incomeOfTier(t)) .. "/s"
			c.name.TextColor3 = Color3.new(1, 1, 1)
		else
			c.orb.BackgroundColor3 = Color3.fromRGB(20, 15, 35)
			c.name.Text = if t == best + 1 then "NEXT: ???" else "???"
			c.name.TextColor3 = Color3.fromRGB(130, 120, 170)
		end
	end
	codexTitle.Text = string.format("COSMIC CODEX  %d/%d  (+%d%% income)", best, Config.MAX_TIER, math.floor((best - 1) * Config.CODEX_BONUS * 100 + 0.5))
end

----------------------------------------------------------------------
-- Missions panel (top-left)
----------------------------------------------------------------------
local missions = Instance.new("Frame")
missions.Size = UDim2.fromOffset(290, 140)
missions.Position = UDim2.fromOffset(10, 48)
missions.BackgroundColor3 = Color3.fromRGB(30, 18, 60)
missions.BackgroundTransparency = 0.15
corner(missions, 12)
stroke(missions, Color3.fromRGB(90, 200, 255), 2)
missions.Parent = gui
label(missions, "MISSIONS", UDim2.new(1, -12, 0, 22), UDim2.fromOffset(6, 3), Color3.fromRGB(140, 220, 255))
type MissionRow = { text: TextLabel, fill: Frame, claim: TextButton }
local missionRows: { MissionRow } = {}
for i = 1, 3 do
	local y = 28 + (i - 1) * 40
	local t = label(missions, "", UDim2.new(1, -96, 0, 20), UDim2.fromOffset(8, y), Color3.new(1, 1, 1))
	t.TextXAlignment = Enum.TextXAlignment.Left
	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1, -100, 0, 8)
	bg.Position = UDim2.fromOffset(8, y + 24)
	bg.BackgroundColor3 = Color3.fromRGB(15, 8, 30)
	corner(bg, 4)
	bg.Parent = missions
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = Color3.fromRGB(90, 200, 255)
	corner(fill, 4)
	fill.Parent = bg
	local claim = button(missions, "", Color3.fromRGB(40, 200, 90), UDim2.fromOffset(80, 32), UDim2.new(1, -88, 0, y + 2))
	claim.Activated:Connect(function()
		Action:FireServer("claimQuest", i)
	end)
	missionRows[i] = { text = t, fill = fill, claim = claim }
end

----------------------------------------------------------------------
-- Toasts
----------------------------------------------------------------------
local toastHolder = Instance.new("Frame")
toastHolder.BackgroundTransparency = 1
toastHolder.Size = UDim2.fromOffset(520, 200)
toastHolder.Position = UDim2.new(0.5, -260, 0, 130)
toastHolder.Parent = gui
local tl = Instance.new("UIListLayout")
tl.Padding = UDim.new(0, 6)
tl.HorizontalAlignment = Enum.HorizontalAlignment.Center
tl.Parent = toastHolder

local KIND_COLORS = {
	info = Color3.fromRGB(60, 60, 110),
	error = Color3.fromRGB(170, 40, 60),
	reward = Color3.fromRGB(40, 150, 80),
	discovery = Color3.fromRGB(200, 120, 20),
}

local function toast(text: string, kind: string)
	local f = Instance.new("TextLabel")
	f.Size = UDim2.fromOffset(if kind == "discovery" then 520 else 420, if kind == "discovery" then 54 else 40)
	f.BackgroundColor3 = KIND_COLORS[kind] or KIND_COLORS.info
	f.Font = FONT
	f.TextScaled = true
	f.TextColor3 = Color3.new(1, 1, 1)
	f.Text = text
	corner(f, 10)
	stroke(f)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = f
	f.Parent = toastHolder
	task.delay(if kind == "discovery" then 4 else 2.5, function()
		TweenService:Create(f, TweenInfo.new(0.4), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
		task.wait(0.45)
		f:Destroy()
	end)
	while #toastHolder:GetChildren() > 5 do
		for _, c in toastHolder:GetChildren() do
			if c:IsA("TextLabel") then
				c:Destroy()
				break
			end
		end
	end
end
NotifyRemote.OnClientEvent:Connect(toast)

----------------------------------------------------------------------
-- Tutorial hint
----------------------------------------------------------------------
local hint = label(gui, "", UDim2.fromOffset(600, 36), UDim2.new(0.5, -300, 1, -130), Color3.fromRGB(255, 255, 160))

----------------------------------------------------------------------
-- Shop
----------------------------------------------------------------------
local shop = Instance.new("Frame")
shop.Size = UDim2.fromOffset(620, 430)
shop.Position = UDim2.new(0.5, -310, 0.5, -215)
shop.BackgroundColor3 = Color3.fromRGB(30, 18, 60)
shop.Visible = false
corner(shop, 18)
stroke(shop, Color3.fromRGB(255, 200, 60), 4)
shop.Parent = gui
label(shop, "COSMIC SHOP", UDim2.new(1, -80, 0, 44), UDim2.fromOffset(20, 8), Color3.fromRGB(255, 220, 90))
local close = button(shop, "X", Color3.fromRGB(200, 50, 70), UDim2.fromOffset(44, 44), UDim2.new(1, -54, 0, 8))
close.Activated:Connect(function()
	shop.Visible = false
end)
shopBtn.Activated:Connect(function()
	shop.Visible = not shop.Visible
end)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -30, 1, -70)
scroll.Position = UDim2.fromOffset(15, 60)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 8
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new()
scroll.Parent = shop
local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.fromOffset(185, 150)
grid.CellPadding = UDim2.fromOffset(10, 10)
grid.Parent = scroll

local passButtons: { [string]: TextButton } = {}

local function shopCard(title: string, desc: string, price: number, color: Color3, onBuy: () -> ()): TextButton
	local card = Instance.new("Frame")
	card.BackgroundColor3 = color
	corner(card, 14)
	stroke(card)
	card.Parent = scroll
	label(card, title, UDim2.new(1, -12, 0, 30), UDim2.fromOffset(6, 6))
	local d = label(card, desc, UDim2.new(1, -12, 0, 50), UDim2.fromOffset(6, 38), Color3.fromRGB(235, 235, 255))
	d.TextWrapped = true
	local b = button(card, "R$ " .. price, Color3.fromRGB(40, 200, 90), UDim2.new(1, -20, 0, 44), UDim2.new(0, 10, 1, -52))
	b.Activated:Connect(onBuy)
	return b
end

local passOrder = { "AutoMerge", "DoubleCash", "ExtraSlots", "VIP" }
local passColors = {
	AutoMerge = Color3.fromRGB(255, 120, 40),
	DoubleCash = Color3.fromRGB(40, 160, 70),
	ExtraSlots = Color3.fromRGB(60, 100, 220),
	VIP = Color3.fromRGB(200, 150, 20),
}
for _, key in passOrder do
	local pass = (Config.GamePasses :: any)[key]
	if pass.id ~= 0 then
		passButtons[key] = shopCard(pass.name, pass.desc, pass.price, passColors[key], function()
			MarketplaceService:PromptGamePassPurchase(player, pass.id)
		end)
	end
end
local prodOrder = { "Boost", "MeteorShower", "SkipRebirth", "CashSmall", "CashLarge" }
local prodDesc = {
	Boost = "Triple income for 15 minutes.",
	MeteorShower = "6 high-tier meteors fall on your board.",
	SkipRebirth = "Get a meteor of your best tier!",
	CashSmall = "10 minutes of income, instantly.",
	CashLarge = "90 minutes of income, instantly.",
}
for _, key in prodOrder do
	local prod = (Config.Products :: any)[key]
	if prod.id ~= 0 then
		shopCard(prod.name, prodDesc[key], prod.price, Color3.fromRGB(110, 60, 170), function()
			MarketplaceService:PromptProductPurchase(player, prod.id)
		end)
	end
end
local hasShop = #scroll:GetChildren() > 1
shopBtn.Visible = hasShop
boostBtn.Visible = Config.Products.Boost.id ~= 0
boostBtn.Activated:Connect(function()
	if Config.Products.Boost.id ~= 0 then
		MarketplaceService:PromptProductPurchase(player, Config.Products.Boost.id)
	end
end)

----------------------------------------------------------------------
-- State binding
----------------------------------------------------------------------
local confirmRebirthUntil = 0
local favoritePrompted = false
local rebirthAnnounced = false
local lastState: any = nil

codexBtn.Activated:Connect(function()
	codexFrame.Visible = not codexFrame.Visible
	if codexFrame.Visible and lastState then
		refreshCodex(lastState.codex)
	end
end)

rebirthBtn.Activated:Connect(function()
	if not lastState or not lastState.canRebirth then
		Action:FireServer("rebirth") -- server explains requirement
		return
	end
	if os.clock() < confirmRebirthUntil then
		confirmRebirthUntil = 0
		Action:FireServer("rebirth")
	else
		confirmRebirthUntil = os.clock() + 3
		toast("Tap again to REBIRTH: income x" .. Economy.format(Config.REBIRTH_BONUS) .. " forever! You keep spawn speed, slots & Codex.", "info")
	end
end)

local function costText(prefix: string, cost: number?, cash: number): (string, boolean)
	if cost == nil then
		return prefix .. "\nMAX", false
	end
	return prefix .. "\n$" .. Economy.format(cost), cash >= cost
end

local function setAffordable(b: TextButton, ok: boolean)
	b.BackgroundTransparency = if ok then 0 else 0.45
end

local function applyState(st: any)
	lastState = st
	cashLabel.Text = "$" .. Economy.format(st.cash)
	incomeLabel.Text = "+" .. Economy.format(st.income) .. "/s" .. (if st.mult > 1 then "  (x" .. Economy.format(st.mult) .. ")" else "")
	if st.boostLeft > 0 then
		boostLabel.Text = string.format("⚡ 3x BOOST %d:%02d", st.boostLeft // 60, st.boostLeft % 60)
	else
		boostLabel.Text = ""
	end
	if st.stormLeft and st.stormLeft > 0 then
		boostLabel.Text = boostLabel.Text .. (if boostLabel.Text ~= "" then "   " else "") .. "☄️ METEOR STORM " .. st.stormLeft .. "s"
	end

	-- Missions
	for i, row in missionRows do
		local q = st.quests and st.quests[i]
		if q then
			row.text.Text = q.text
			row.fill.Size = UDim2.fromScale(math.clamp(q.progress / q.target, 0, 1), 1)
			if q.done then
				row.claim.Text = "CLAIM"
				row.claim.BackgroundTransparency = 0
			else
				row.claim.Text = if q.kind == "play"
					then string.format("%d:%02d", (q.target - q.progress) // 60, (q.target - q.progress) % 60)
					elseif q.kind == "tier" then "..."
					else q.progress .. "/" .. q.target
				row.claim.BackgroundTransparency = 0.6
			end
		else
			row.text.Text = ""
		end
	end

	-- Goal panel
	local nextTier = math.min(Config.MAX_TIER, st.codex + 1)
	local discovered = st.codex >= Config.MAX_TIER
	local target = Config.TIERS[nextTier]
	swatch.BackgroundColor3 = if discovered then Color3.fromRGB(255, 255, 160) else target.color
	if discovered then
		goalTitle.Text = "ALL 35 DISCOVERED! You are a Cosmic Legend"
		goalSub.Text = "Keep rebirthing to climb the leaderboard"
	else
		goalTitle.Text = "NEXT DISCOVERY: " .. target.name
		local need = Config.TIERS[nextTier - 1]
		goalSub.Text = string.format(
			"Merge two %s · Codex %d/%d = +%d%% income forever",
			need.name,
			st.codex,
			Config.MAX_TIER,
			math.floor(st.codexBonus * 100 + 0.5)
		)
	end
	barFill.Size = UDim2.fromScale(st.codex / Config.MAX_TIER, 1)
	if codexFrame.Visible then
		refreshCodex(st.codex)
	end

	local t, ok = costText("Buy " .. Config.TIERS[st.spawnTier].name, st.buyCost, st.cash)
	buyBtn.Text = t
	setAffordable(buyBtn, ok and st.filled < st.slots)

	mergeBtn.Text = if st.passes.AutoMerge then "MERGE ALL\n(auto ON)" else "MERGE ALL"

	t, ok = costText(string.format("Faster Spawns (%.1fs)", st.spawnInterval), st.spawnCost, st.cash)
	spawnBtn.Text = t
	setAffordable(spawnBtn, ok)

	if st.qualityCost == nil then
		local nextTier = st.spawnTier + 1
		qualityBtn.Text = if nextTier <= Config.MAX_TIER
			then "Better Meteors\nNeed best tier " .. math.min(Config.MAX_TIER, nextTier + 4)
			else "Better Meteors\nMAX"
		setAffordable(qualityBtn, false)
	else
		t, ok = costText("Spawn " .. Config.TIERS[st.spawnTier + 1].name, st.qualityCost, st.cash)
		qualityBtn.Text = t
		setAffordable(qualityBtn, ok)
	end

	t, ok = costText(string.format("+1 Slot (%d/%d)", st.filled, st.slots), st.slotCost, st.cash)
	slotBtn.Text = t
	setAffordable(slotBtn, ok)

	if st.canRebirth then
		if not rebirthAnnounced then
			rebirthAnnounced = true
			toast("REBIRTH unlocked! Your income gets x" .. Economy.format(Config.REBIRTH_BONUS) .. " FOREVER. Press Rebirth →", "discovery")
		end
		rebirthBtn.Text = "REBIRTH!\nx" .. Economy.format(Config.REBIRTH_BONUS ^ st.rebirths) .. " → x" .. Economy.format(Config.REBIRTH_BONUS ^ (st.rebirths + 1))
		setAffordable(rebirthBtn, true)
	else
		rebirthBtn.Text = string.format("Rebirth\nNeed tier %d (best %d)", st.rebirthTier, st.bestTier)
		setAffordable(rebirthBtn, false)
	end

	dailyBtn.Text = if st.dailyReady then "📅 Daily!" else "📅 Day " .. st.streak
	if st.giftWait == nil then
		giftBtn.Visible = false
	elseif st.giftWait <= 0 then
		giftBtn.Visible = true
		giftBtn.Text = "🎁 CLAIM!"
		setAffordable(giftBtn, true)
	else
		giftBtn.Visible = true
		giftBtn.Text = string.format("🎁 %d:%02d", st.giftWait // 60, st.giftWait % 60)
		setAffordable(giftBtn, false)
	end
	-- Ask once per session to favorite after real engagement (merges >= 30)
	if not favoritePrompted and st.merges >= 30 then
		favoritePrompted = true
		task.delay(2, function()
			pcall(AvatarEditorService.PromptSetFavorite, AvatarEditorService, game.PlaceId, Enum.AvatarItemType.Asset, true)
		end)
	end
	setAffordable(dailyBtn, st.dailyReady)

	for key, b in passButtons do
		if st.passes[key] then
			b.Text = "OWNED"
			b.Active = false
			b.AutoButtonColor = false
		end
	end

	-- Tutorial
	if st.merges == 0 then
		hint.Text = "Tap a meteor, then tap another of the SAME number to merge!"
	elseif st.merges < 6 then
		hint.Text = "Merged meteors earn way more cash. Keep merging!"
	elseif st.spawnLevel == 0 and st.cash >= (st.spawnCost or math.huge) then
		hint.Text = "Upgrade Faster Spawns to get more meteors →"
	elseif st.filled >= st.slots then
		hint.Text = "Board full! Press MERGE ALL →"
	elseif st.canRebirth and st.rebirths == 0 then
		hint.Text = "You can REBIRTH for a permanent income bonus!"
	else
		hint.Text = ""
	end
end

StateRemote.OnClientEvent:Connect(function(st)
	local ok, err = pcall(applyState, st)
	if not ok then
		warn("[MeteorMerge UI] state update failed:", err)
	end
end)

-- Daily/gift button pulse
task.spawn(function()
	while true do
		task.wait(0.6)
		if lastState and lastState.dailyReady then
			dailyBtn.Rotation = if dailyBtn.Rotation == 0 then 4 else 0
		else
			dailyBtn.Rotation = 0
		end
		if lastState and lastState.canRebirth then
			rebirthBtn.Rotation = if rebirthBtn.Rotation == 0 then 3 else 0
		else
			rebirthBtn.Rotation = 0
		end
		if lastState and lastState.giftWait == 0 then
			giftBtn.Rotation = if giftBtn.Rotation == 0 then -4 else 0
		else
			giftBtn.Rotation = 0
		end
	end
end)
