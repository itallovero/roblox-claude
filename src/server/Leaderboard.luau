--!strict
-- Global leaderboard (OrderedDataStore) displayed on a board in the hub. Original work, EXP-002.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Leaderboard = {}

local REFRESH = 90
local store: OrderedDataStore? = nil
pcall(function()
	store = DataStoreService:GetOrderedDataStore("MeteorMerge_Leader_v1")
end)

local rows: { TextLabel } = {}
local names: { [number]: string } = {}

local function score(profile: any): number
	return math.floor((profile.rebirths or 0) * 100 + (profile.bestTierEver or 1))
end

function Leaderboard.submit(player: Player, profile: any)
	local ds = store
	if not ds or game.GameId == 0 then
		return
	end
	pcall(function()
		ds:SetAsync("u_" .. player.UserId, score(profile))
	end)
end

local function nameOf(userId: number): string
	if names[userId] then
		return names[userId]
	end
	local ok, n = pcall(Players.GetNameFromUserIdAsync, Players, userId)
	local name = if ok and n then n else "Player"
	names[userId] = name
	return name
end

local function buildBoard()
	local board = Instance.new("Part")
	board.Name = "Leaderboard"
	board.Anchored = true
	board.CanCollide = true
	board.Size = Vector3.new(18, 22, 1)
	local a = math.rad(22.5)
	local pos = Vector3.new(math.cos(a) * 21, 12, math.sin(a) * 21)
	board.CFrame = CFrame.lookAt(pos, Vector3.new(0, 12, 0))
	board.Material = Enum.Material.Neon
	board.Color = Color3.fromRGB(60, 30, 120)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 25
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(20, 12, 40)
	bg.Parent = gui
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0.12, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(255, 220, 80)
	title.Text = "🏆 TOP COSMIC MERGERS"
	title.Parent = bg
	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, 0, 0.05, 0)
	sub.Position = UDim2.fromScale(0, 0.12)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.FredokaOne
	sub.TextScaled = true
	sub.TextColor3 = Color3.fromRGB(180, 180, 255)
	sub.Text = "Rebirths × 100 + best tier"
	sub.Parent = bg
	for i = 1, 10 do
		local row = Instance.new("TextLabel")
		row.Size = UDim2.new(0.94, 0, 0.075, 0)
		row.Position = UDim2.new(0.03, 0, 0.18 + (i - 1) * 0.081, 0)
		row.BackgroundTransparency = 1
		row.Font = Enum.Font.FredokaOne
		row.TextScaled = true
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.TextColor3 = if i == 1
			then Color3.fromRGB(255, 215, 0)
			elseif i == 2 then Color3.fromRGB(220, 220, 230)
			elseif i == 3 then Color3.fromRGB(230, 150, 80)
			else Color3.new(1, 1, 1)
		row.Text = i .. ". —"
		row.Parent = bg
		rows[i] = row
	end
	gui.Parent = board
	board.Parent = Workspace:FindFirstChild("Map") or Workspace
end

local function refresh()
	local ds = store
	if not ds or game.GameId == 0 then
		return
	end
	local ok, pages = pcall(function()
		return ds:GetSortedAsync(false, 10)
	end)
	if not ok or not pages then
		return
	end
	local entries = (pages :: any):GetCurrentPage()
	for i = 1, 10 do
		local e = entries[i]
		if e then
			local userId = tonumber(string.sub(e.key, 3)) or 0
			local r = e.value // 100
			local t = e.value % 100
			rows[i].Text = string.format("%d. %s  —  %d rebirths · tier %d", i, nameOf(userId), r, t)
		else
			rows[i].Text = i .. ". —"
		end
	end
end

function Leaderboard.start()
	buildBoard()
	task.spawn(function()
		while true do
			refresh()
			task.wait(REFRESH)
		end
	end)
end

return Leaderboard
